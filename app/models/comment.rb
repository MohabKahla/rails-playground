class Comment < ApplicationRecord
    # Validations
  validates :title, presence: true
  validates :content, presence: true

  # Validation callbacks
  before_validation { puts "🔔 Comment: before_validation 1" }
  before_validation { puts "🔔 Comment: before_validation 2" }
  after_validation { puts "🔔 Comment: after_validation 1" }
  after_validation { puts "🔔 Comment: after_validation 2" }

  # Save callbacks
  before_save { puts "🔔 Comment: before_save 1" }
  before_save { puts "🔔 Comment: before_save 2" }
  around_save :log_around_save1
  around_save :log_around_save2
  after_save { puts "🔔 Comment: after_save 1" }
  after_save { puts "🔔 Comment: after_save 2" }

  # Create callbacks
  before_create { puts "🔔 Comment: before_create 1" }
  before_create { puts "🔔 Comment: before_create 2" }
  around_create :log_around_create1
  around_create :log_around_create2
  after_create { puts "🔔 Comment: after_create 1" }
  after_create { puts "🔔 Comment: after_create 2" }

  # Update callbacks
  before_update { puts "🔔 Comment: before_update 1" }
  before_update { puts "🔔 Comment: before_update 2" }
  around_update :log_around_update1
  around_update :log_around_update2
  after_update { puts "🔔 Comment: after_update 1" }
  after_update { puts "🔔 Comment: after_update 2" }

  # Commit callbacks
  after_commit { puts "🔔 Comment: after_commit 1" }
  after_commit { puts "🔔 Comment: after_commit 2" }
  after_create_commit { puts "🔔 Comment: after_create_commit 1" }
  after_create_commit { puts "🔔 Comment: after_create_commit 2" }
  after_update_commit { puts "🔔 Comment: after_update_commit 1" }
  after_update_commit { puts "🔔 Comment: after_update_commit 2" }
  after_save_commit { puts "🔔 Comment: after_save_commit 1" }
  after_save_commit { puts "🔔 Comment: after_save_commit 2" }

  # Rollback callback
  after_rollback { puts "🔔 Comment: after_rollback 1" }
  after_rollback { puts "🔔 Comment: after_rollback 2" }

  # Destroy callbacks
  before_destroy { puts "🔔 Comment: before_destroy 1" }
  before_destroy { puts "🔔 Comment: before_destroy 2" }
  around_destroy  :log_around_destroy1
  around_destroy  :log_around_destroy2
  after_destroy { puts "🔔 Comment: after_destroy 1" }
  after_destroy { puts "🔔 Comment: after_destroy 2" }
  after_destroy_commit { puts "🔔 Comment: after_destroy_commit 1" }
  after_destroy_commit { puts "🔔 Comment: after_destroy_commit 2" }

  private

  def log_around_save1
    puts "🔔 Comment: around_save 1 (before yield)"
    yield
    puts "🔔 Comment: around_save 1 (after yield)"
  end

  def log_around_create1
    puts "🔔 Comment: around_create 1 (before yield)"
    yield
    puts "🔔 Comment: around_create 1 (after yield)"
  end

  def log_around_update1
    puts "🔔 Comment: around_update 1 (before yield)"
    yield
    puts "🔔 Comment: around_update 1 (after yield)"
  end

  def log_around_destroy1
    puts "🔔 Comment: around_destroy 1 (before yield)"
    yield
    puts "🔔 Comment: around_destroy 1 (after yield)"
  end

  def log_around_save2
    puts "🔔 Comment: around_save 2 (before yield)"
    yield
    puts "🔔 Comment: around_save 2 (after yield)"
  end

  def log_around_create2
    puts "🔔 Comment: around_create 2 (before yield)"
    yield
    puts "🔔 Comment: around_create 2 (after yield)"
  end

  def log_around_update2
    puts "🔔 Comment: around_update 2 (before yield)"
    yield
    puts "🔔 Comment: around_update 2 (after yield)"
  end

  def log_around_destroy2
    puts "🔔 Comment: around_destroy 2 (before yield)"
    yield
    puts "🔔 Comment: around_destroy 2 (after yield)"
  end
end
