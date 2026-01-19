class DemosController < ApplicationController
  def index
    # Homepage - will show all demo scenarios
  end

  def show
    @scenario_id = params[:id]
    @callback_logs = CallbackLog.for_scenario(@scenario_id).ordered
    @scenario_title = session[:scenario_title] || "Callback Timeline"
    @scenario_description = session[:scenario_description] || ""
  end

  def basic_create
    scenario_id = run_scenario("Basic Create", "Create a single order and observe all callbacks") do
      Order.create!(
        number: "ORDER-#{Time.current.to_i}",
        status: "pending",
        total_amount: 100.00
      )
    end

    redirect_to demo_path(scenario_id)
  end

  def basic_update
    scenario_id = run_scenario("Basic Update", "Create an order, then update it") do
      order = Order.create!(
        number: "ORDER-#{Time.current.to_i}",
        status: "pending",
        total_amount: 100.00
      )

      # Clear logs between operations for clarity
      sleep 0.01

      order.update!(status: "completed", total_amount: 150.00)
    end

    redirect_to demo_path(scenario_id)
  end

  def basic_destroy
    scenario_id = run_scenario("Basic Destroy", "Create an order, then destroy it") do
      order = Order.create!(
        number: "ORDER-#{Time.current.to_i}",
        status: "pending",
        total_amount: 100.00
      )

      sleep 0.01

      order.destroy!
    end

    redirect_to demo_path(scenario_id)
  end

  def after_commit_variants
    scenario_id = run_scenario(
      "After Commit Variants",
      "Compare after_commit, after_create_commit, after_update_commit, and after_save_commit"
    ) do
      Order.create!(
        number: "ORDER-#{Time.current.to_i}",
        status: "pending",
        total_amount: 100.00
      )
    end

    redirect_to demo_path(scenario_id)
  end

  def transaction_create
    scenario_id = run_scenario(
      "Transaction with Create",
      "Create an order inside an explicit transaction - note when after_commit fires"
    ) do
      ActiveRecord::Base.transaction do
        Order.create!(
          number: "ORDER-#{Time.current.to_i}",
          status: "pending",
          total_amount: 100.00
        )
      end
    end

    redirect_to demo_path(scenario_id)
  end

  def transaction_create_and_update
    scenario_id = run_scenario(
      "Transaction with Create + Update (KEY DEMO!)",
      "Create an order, then update it in the same transaction. Watch how BOTH after_create_commit and after_update_commit fire AFTER the transaction completes!"
    ) do
      ActiveRecord::Base.transaction do
        order = Order.create!(
          number: "ORDER-#{Time.current.to_i}",
          status: "pending",
          total_amount: 100.00
        )

        sleep 0.01  # Small delay to see separation in logs

        order.update!(status: "completed", total_amount: 150.00)
      end
    end

    redirect_to demo_path(scenario_id)
  end

  def rollback_scenario
    scenario_id = run_scenario(
      "Transaction Rollback",
      "Start a transaction, create an order, then raise an error to trigger rollback. Note: after_rollback fires, but after_commit does NOT!"
    ) do
      begin
        ActiveRecord::Base.transaction do
          Order.create!(
            number: "ORDER-#{Time.current.to_i}",
            status: "pending",
            total_amount: 100.00
          )

          # Intentionally raise an error to trigger rollback
          raise ActiveRecord::Rollback, "Intentional rollback for demo"
        end
      rescue => e
        Rails.logger.info "Caught exception: #{e.message}"
      end
    end

    redirect_to demo_path(scenario_id)
  end

  def nested_transaction
    scenario_id = run_scenario(
      "Nested Transaction (Savepoints)",
      "Create an order in an outer transaction, update in a nested transaction. Note: after_commit only fires after the OUTERMOST transaction completes!"
    ) do
      ActiveRecord::Base.transaction do
        order = Order.create!(
          number: "ORDER-#{Time.current.to_i}",
          status: "pending",
          total_amount: 100.00
        )

        sleep 0.01

        # Nested transaction (becomes a savepoint in PostgreSQL)
        ActiveRecord::Base.transaction(requires_new: true) do
          order.update!(status: "processing", total_amount: 125.00)
        end

        sleep 0.01

        order.update!(status: "completed", total_amount: 150.00)
      end
    end

    redirect_to demo_path(scenario_id)
  end

  def validation_failure
    scenario_id = run_scenario(
      "Validation Failure",
      "Try to create an order with invalid data. Note: before_validation and after_validation fire, but save/create/commit callbacks do NOT!"
    ) do
      begin
        Order.create!(
          number: "",  # Invalid - required field
          status: "pending",
          total_amount: 100.00
        )
      rescue ActiveRecord::RecordInvalid => e
        Rails.logger.info "Validation failed: #{e.message}"
      end
    end

    redirect_to demo_path(scenario_id)
  end

  private

  def run_scenario(title, description)
    # Generate unique scenario ID
    scenario_id = CallbackTracker.generate_scenario_id

    # Clear any existing logs for this scenario
    CallbackTracker.clear_scenario(scenario_id)

    # Set the scenario ID in thread-local storage
    Order.current_scenario_id = scenario_id

    # Store title and description in session
    session[:scenario_title] = title
    session[:scenario_description] = description

    begin
      # Run the scenario block
      yield
    ensure
      # Clear the scenario ID
      Order.current_scenario_id = nil
    end

    scenario_id
  end
end
