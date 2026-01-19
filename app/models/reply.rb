class Reply < ApplicationRecord
  belongs_to :post

  # Validations
  validates :title, presence: true
  validates :content, presence: true

  # Validation callbacks
  before_validation { puts "🔔 Reply: before_validation" }
  after_validation { puts "🔔 Reply: after_validation" }

  # Save callbacks
  before_save { puts "🔔 Reply: before_save" }
  around_save :log_around_save
  after_save { puts "🔔 Reply: after_save" }

  # Create callbacks
  before_create { puts "🔔 Reply: before_create" }
  around_create :log_around_create
  after_create { puts "🔔 Reply: after_create" }

  # Update callbacks
  before_update { puts "🔔 Reply: before_update" }
  around_update :log_around_update
  after_update { puts "🔔 Reply: after_update" }

  # Commit callbacks
  after_commit { puts "🔔 Reply: after_commit" }
  after_create_commit { puts "🔔 Reply: after_create_commit" }
  after_update_commit { puts "🔔 Reply: after_update_commit" }
  after_save_commit { puts "🔔 Reply: after_save_commit" }

  # Rollback callback
  after_rollback { puts "🔔 Reply: after_rollback" }

  # Destroy callbacks
  before_destroy { puts "🔔 Reply: before_destroy" }
  around_destroy :log_around_destroy
  after_destroy { puts "🔔 Reply: after_destroy" }
  after_destroy_commit { puts "🔔 Reply: after_destroy_commit" }

  private

  def log_around_save
    puts "🔔 Reply: around_save (before yield)"
    yield
    puts "🔔 Reply: around_save (after yield)"
  end

  def log_around_create
    puts "🔔 Reply: around_create (before yield)"
    yield
    puts "🔔 Reply: around_create (after yield)"
  end

  def log_around_update
    puts "🔔 Reply: around_update (before yield)"
    yield
    puts "🔔 Reply: around_update (after yield)"
  end

  def log_around_destroy
    puts "🔔 Reply: around_destroy (before yield)"
    yield
    puts "🔔 Reply: around_destroy (after yield)"
  end
end
