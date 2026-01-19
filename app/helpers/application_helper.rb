module ApplicationHelper
  def log_type_color(log_type)
    case log_type
    when "info"
      "bg-blue-500 text-white"
    when "debug"
      "bg-gray-500 text-white"
    when "warning"
      "bg-yellow-500 text-white"
    when "error"
      "bg-red-500 text-white"
    when "llm_request"
      "bg-purple-500 text-white"
    when "llm_response"
      "bg-green-500 text-white"
    when "compaction"
      "bg-orange-500 text-white"
    when "token_count"
      "bg-teal-500 text-white"
    else
      "bg-gray-400 text-white"
    end
  end
end
