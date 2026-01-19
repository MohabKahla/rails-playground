class Post < ApplicationRecord
  # Associations
  has_many :replies, dependent: :destroy
  accepts_nested_attributes_for :replies, allow_destroy: true

  # Validations
  validates :title, presence: true
  validates :content, presence: true

  # Validation callbacks
  before_validation { puts "🔔 Post: before_validation" }
  after_validation { puts "🔔 Post: after_validation" }


  # Save callbacks
  before_save { puts "🔔 Post: before_save" }
  around_save :log_around_save
  after_save { puts "🔔 Post: after_save" }

  # Create callbacks
  before_create { puts "🔔 Post: before_create" }
  around_create :log_around_create
  after_create { puts "🔔 Post: after_create" }

  # Update callbacks
  before_update { puts "🔔 Post: before_update" }
  around_update :log_around_update
  after_update { puts "🔔 Post: after_update" }

  # Commit callbacks
  after_commit { puts "🔔 Post: after_commit" }
  after_create_commit { puts "🔔 Post: after_create_commit" }
  after_update_commit { puts "🔔 Post: after_update_commit" }
  after_save_commit { puts "🔔 Post: after_save_commit" }

  # Rollback callback
  after_rollback { puts "🔔 Post: after_rollback" }

  # Destroy callbacks
  before_destroy { puts "🔔 Post: before_destroy" }
  around_destroy :log_around_destroy
  after_destroy { puts "🔔 Post: after_destroy" }
  after_destroy_commit { puts "🔔 Post: after_destroy_commit" }

  private

  def log_around_save
    puts "🔔 Post: around_save (before yield)"
    yield
    puts "🔔 Post: around_save (after yield)"
  end

  def log_around_create
    puts "🔔 Post: around_create (before yield)"
    yield
    puts "🔔 Post: around_create (after yield)"
  end

  def log_around_update
    puts "🔔 Post: around_update (before yield)"
    yield
    puts "🔔 Post: around_update (after yield)"
  end

  def log_around_destroy
    puts "🔔 Post: around_destroy (before yield)"
    yield
    puts "🔔 Post: around_destroy (after yield)"
  end
end
  # validate {raise ActiveRecord::RecordInvalid}
  # validate {errors.add 'base', 'mohab'}
  # after_validation { Comment.create!(title: 'warning', content: 'kindly, drop your db') }