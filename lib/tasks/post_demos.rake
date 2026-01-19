namespace :post_demos do
  desc "Demo: Basic create - shows full callback chain"
  task create: :environment do
    puts "\n" + "="*41
    puts "DEMO: Basic Create"
    puts "="*41 + "\n"

    Post.create!(
      title: "My First Post",
      content: "This is the content of my first post"
    )

    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Basic update - create then update"
  task update: :environment do

    post = Post.last

    puts "\n" + "-"*41
    puts "Updating the post..."
    puts "-"*41 + "\n"

    post.update!(
      title: "Updated Title",
      content: "Updated content"
    )

    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Basic destroy - create then destroy"
  task destroy: :environment do
    puts "\n" + "="*41
    puts "DEMO: Basic Destroy"
    puts "="*41 + "\n"

    post = Post.last

    puts "\n" + "-"*41
    puts "Destroying the post..."
    puts "-"*41 + "\n"

    post.destroy!

    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Transaction with create - after_commit waits for transaction"
  task transaction_create: :environment do
    puts "\n" + "="*41
    puts "DEMO: Transaction with Create"
    puts "Note: after_commit callbacks fire AFTER the transaction completes"
    puts "="*41 + "\n"

    ActiveRecord::Base.transaction do
      puts "🔷 INSIDE TRANSACTION - Creating post..."
      Post.create!(
        title: "Post in Transaction",
        content: "Created inside a transaction"
      )
      puts "🔷 STILL INSIDE TRANSACTION - Post created, but not committed yet"
    end

    puts "\n🔶 OUTSIDE TRANSACTION - Now the transaction has committed!\n"
    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Create + Update in same transaction (KEY DEMO!)"
  task transaction_create_and_update: :environment do
    puts "\n" + "="*41
    puts "DEMO: Create + Update in Same Transaction (KEY DEMO!)"
    puts "Watch how BOTH after_create_commit AND after_update_commit fire AFTER transaction!"
    puts "="*41 + "\n"

    ActiveRecord::Base.transaction do
      puts "🔷 INSIDE TRANSACTION - Creating post..."
      post = Post.create!(
        title: "Original in Transaction",
        content: "Original content"
      )

      puts "\n🔷 STILL INSIDE TRANSACTION - Now updating the same post..."
      post.update!(
        title: "Updated in Transaction",
        content: "Updated content"
      )

      puts "\n🔷 STILL INSIDE TRANSACTION - Both create and update done, but not committed yet"
    end

    puts "\n🔶 OUTSIDE TRANSACTION - Transaction committed!"
    puts "🔥 Notice: BOTH after_create_commit AND after_update_commit fired AFTER the transaction!\n"
    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Rollback scenario - after_rollback fires, after_commit does NOT"
  task rollback_scenario: :environment do
    puts "\n" + "="*41
    puts "DEMO: Transaction Rollback"
    puts "Watch: after_rollback fires, but after_commit does NOT"
    puts "="*41 + "\n"

    begin
      ActiveRecord::Base.transaction do
        puts "🔷 INSIDE TRANSACTION - Creating post..."
        Post.create!(
          title: "Post that will rollback",
          content: "This won't be saved"
        )

        puts "\n🔷 INSIDE TRANSACTION - Raising error to trigger rollback..."
        raise ActiveRecord::Rollback, "Intentional rollback for demo"
      end
    rescue => e
      puts "Caught exception: #{e.message}"
    end

    puts "\n🔶 OUTSIDE TRANSACTION - Rolled back!"
    puts "🔥 Notice: after_rollback fired, but after_commit did NOT!\n"
    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Nested transaction (savepoints) - after_commit only fires after outermost"
  task nested_transaction: :environment do
    puts "\n" + "="*41
    puts "DEMO: Nested Transactions (Savepoints)"
    puts "Watch: after_commit only fires after OUTERMOST transaction completes"
    puts "="*41 + "\n"

    ActiveRecord::Base.transaction do
      puts "🔷 OUTER TRANSACTION - Creating first post..."
      post = Post.create!(
        title: "Outer Transaction Post",
        content: "Created in outer transaction"
      )

      puts "\n🔷 OUTER TRANSACTION - Starting nested transaction..."
      ActiveRecord::Base.transaction(requires_new: true) do
        puts "  🔹 NESTED TRANSACTION - Updating post..."
        post.update!(
          title: "Updated in Nested",
          content: "Updated in nested transaction (savepoint)"
        )
        puts "  🔹 NESTED TRANSACTION - Update done, exiting nested transaction..."
      end

      puts "\n🔷 OUTER TRANSACTION - Back in outer transaction"
      puts "🔷 OUTER TRANSACTION - Updating again..."
      post.update!(
        title: "Final Update",
        content: "Final update in outer transaction"
      )

      puts "\n🔷 OUTER TRANSACTION - About to commit outermost transaction..."
    end

    puts "\n🔶 OUTSIDE ALL TRANSACTIONS - Committed!"
    puts "🔥 Notice: All after_commit callbacks waited until the OUTERMOST transaction committed!\n"
    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Nested attributes - create post with replies in one transaction"
  task nested_attributes: :environment do
    puts "\n" + "="*41
    puts "DEMO: Nested Attributes"
    puts "Watch: Parent and child callbacks all fire after OUTERMOST transaction"
    puts "="*41 + "\n"

    # ActiveRecord::Base.transaction do
      # puts "🔷 INSIDE TRANSACTION - Creating post with nested replies..."

      Post.create!(
        title: "Post with Replies",
        content: "This post has replies created via nested attributes",
        replies_attributes: [
          { title: "Second Reply", content: "Second reply via nested attributes" }
        ]
      )

      # puts "🔷 STILL INSIDE TRANSACTION - Post and replies created, not committed yet"
    # end

    puts "\n🔶 OUTSIDE TRANSACTION - Transaction committed!"
    puts "🔥 Notice: ALL callbacks (post + replies) waited until transaction completion!\n"
    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: Validation failure - only validation callbacks fire"
  task validation_failure: :environment do
    puts "\n" + "="*41
    puts "DEMO: Validation Failure"
    puts "Watch: Only before_validation and after_validation fire, no save/commit callbacks"
    puts "="*41 + "\n"

    begin
      Post.create!(
        title: "",  # Invalid - required field
        content: "Some content"
      )
    rescue ActiveRecord::RecordInvalid => e
      puts "\n❌ Validation failed: #{e.message}"
      puts "🔥 Notice: Only validation callbacks fired, NO save/create/commit callbacks!\n"
    end

    puts "\n✅ Demo completed!\n\n"
  end

  desc "Demo: All scenarios - run all demos in sequence"
  task all: :environment do
    puts "\n" + "="*41
    puts "RUNNING ALL POST DEMOS"
    puts "="*41 + "\n"

    Rake::Task['post_demos:create'].execute
    sleep 1
    Rake::Task['post_demos:update'].reenable
    Rake::Task['post_demos:update'].execute
    sleep 1
    Rake::Task['post_demos:destroy'].reenable
    Rake::Task['post_demos:destroy'].execute
    sleep 1
    Rake::Task['post_demos:transaction_create'].reenable
    Rake::Task['post_demos:transaction_create'].execute
    sleep 1
    Rake::Task['post_demos:transaction_create_and_update'].reenable
    Rake::Task['post_demos:transaction_create_and_update'].execute
    sleep 1
    Rake::Task['post_demos:rollback_scenario'].reenable
    Rake::Task['post_demos:rollback_scenario'].execute
    sleep 1
    Rake::Task['post_demos:nested_transaction'].reenable
    Rake::Task['post_demos:nested_transaction'].execute
    sleep 1
    Rake::Task['post_demos:nested_attributes'].reenable
    Rake::Task['post_demos:nested_attributes'].execute
    sleep 1
    Rake::Task['post_demos:validation_failure'].reenable
    Rake::Task['post_demos:validation_failure'].execute

    puts "\n" + "="*41
    puts "ALL DEMOS COMPLETED!"
    puts "="*41 + "\n"
  end
end
