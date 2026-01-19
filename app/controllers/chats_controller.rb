# frozen_string_literal: true

class ChatsController < ApplicationController
  before_action :set_session, only: [:show, :send_message, :clear_logs]

  # GET /chats
  def index
    @sessions = ChatSession.order(created_at: :desc).limit(50)
  end

  # GET /chats/new
  def new
    @session = ChatSession.new
  end

  # POST /chats
  def create
    @session = ChatAgent.create_session(
      system_message: session_params[:system_message],
      model: session_params[:model].presence,
      metadata: build_metadata
    )

    redirect_to chat_path(@session), notice: "Chat session created successfully!"
  rescue ActiveRecord::RecordInvalid => e
    @session = ChatSession.new(session_params)
    flash.now[:alert] = "Failed to create session: #{e.message}"
    render :new, status: :unprocessable_entity
  end

  # GET /chats/:id
  def show
    @agent = ChatAgent.new(@session)
    @messages = @session.active_messages
    @logs = @session.ordered_logs
    @context = @agent.full_context
  end

  # POST /chats/:id/send_message
  def send_message
    agent = ChatAgent.new(@session)
    result = agent.send_message(message_params[:content])

    if result[:success]
      # Respond with Turbo Stream to update messages and logs
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.append("messages", partial: "chats/message", locals: {
              message: ChatMessage.find(result[:user_message_id])
            }),
            turbo_stream.append("messages", partial: "chats/message", locals: {
              message: ChatMessage.find(result[:assistant_message_id])
            }),
            turbo_stream.update("logs", partial: "chats/logs", locals: {
              logs: @session.ordered_logs
            }),
            turbo_stream.update("message_form", partial: "chats/message_form", locals: {
              session: @session
            })
          ]
        end
        format.html { redirect_to chat_path(@session) }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.update("error", partial: "chats/error", locals: {
            error: result[:error]
          })
        end
        format.html do
          flash[:alert] = "Error: #{result[:error]}"
          redirect_to chat_path(@session)
        end
      end
    end
  end

  # DELETE /chats/:id/clear_logs
  def clear_logs
    @session.chat_agent_logs.destroy_all

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update("logs", partial: "chats/logs", locals: {
          logs: []
        })
      end
      format.html { redirect_to chat_path(@session), notice: "Logs cleared successfully!" }
    end
  end

  private

  def set_session
    @session = ChatSession.find(params[:id])
  end

  def session_params
    params.require(:chat_session).permit(:system_message, :model)
  end

  def message_params
    params.require(:message).permit(:content)
  end

  def build_metadata
    {
      max_context_tokens: ENV["AGENT_MAX_CONTEXT_TOKENS"]&.to_i || 8000,
      max_response_tokens: ENV["AGENT_MAX_RESPONSE_TOKENS"]&.to_i || 1000,
      compact_trigger_ratio: ENV["AGENT_COMPACT_TRIGGER_RATIO"]&.to_f || 0.8,
      min_messages_to_keep: ENV["AGENT_MIN_MESSAGES_TO_KEEP"]&.to_i || 6
    }
  end
end
