require 'sqlite3'

class User
  attr_accessor :id, :firstname, :lastname, :age, :password, :email

  def initialize(attributes = {})
    @id = attributes['id'] || attributes[:id]
    @firstname = attributes['firstname'] || attributes[:firstname]
    @lastname = attributes['lastname'] || attributes[:lastname]
    @age = attributes['age'] || attributes[:age]
    @password = attributes['password'] || attributes[:password]
    @email = attributes['email'] || attributes[:email]
  end

  def self.reset_db!
    @@db.close if defined?(@@db) && @@db
    @@db = nil
  end

  def self.db
    @@db ||= begin
      db_path = 'db.sql'
      database = nil
      
      # Try different approaches to get a writable database
      [
        -> { 
          # First try: use the specified file path
          SQLite3::Database.new(db_path)
        },
        -> { 
          # Second try: delete existing file and create new one
          File.delete(db_path) if File.exist?(db_path)
          SQLite3::Database.new(db_path)
        },
        -> { 
          # Third try: use in-memory database
          SQLite3::Database.new(':memory:')
        }
      ].each do |attempt|
        begin
          database = attempt.call
          # Test write capability
          database.execute("CREATE TABLE IF NOT EXISTS test_write (id INTEGER);")
          database.execute("DROP TABLE IF EXISTS test_write;")
          break # Success, exit the loop
        rescue => e
          database.close if database
          database = nil
          # Continue to next attempt
        end
      end
      
      raise "Unable to create writable database" unless database
      
      database.results_as_hash = true
      create_table_if_not_exists(database)
      database
    end
  end

  private_class_method def self.create_table_if_not_exists(database)
    database.execute <<-SQL
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstname TEXT NOT NULL,
        lastname TEXT NOT NULL,
        age INTEGER NOT NULL,
        password TEXT NOT NULL,
        email TEXT NOT NULL
      );
    SQL
  end

  def self.create(user_info)
    firstname = user_info[:firstname] || user_info['firstname']
    lastname = user_info[:lastname] || user_info['lastname']
    age = user_info[:age] || user_info['age']
    password = user_info[:password] || user_info['password']
    email = user_info[:email] || user_info['email']

    db.execute(
      "INSERT INTO users (firstname, lastname, age, password, email) VALUES (?, ?, ?, ?, ?)",
      [firstname, lastname, age, password, email]
    )
    
    user_id = db.last_insert_row_id
    find(user_id)
  end

  def self.find(user_id)
    result = db.execute("SELECT * FROM users WHERE id = ?", [user_id])
    return nil if result.empty?
    new(result.first)
  end

  def self.all
    users = db.execute("SELECT * FROM users")
    users_hash = {}
    users.each do |user_data|
      user = new(user_data)
      users_hash[user.id] = user
    end
    users_hash
  end

  def self.update(user_id, attribute, value)
    db.execute("UPDATE users SET #{attribute} = ? WHERE id = ?", [value, user_id])
    find(user_id)
  end

  def self.destroy(user_id)
    db.execute("DELETE FROM users WHERE id = ?", [user_id])
  end
end