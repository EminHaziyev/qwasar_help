require 'sqlite3'

class User
  def initialize
    @db = SQLite3::Database.new('db/db.sql')
    @db.results_as_hash = true
    create_table_if_not_exists
  end

  private

  def create_table_if_not_exists
    @db.execute <<-SQL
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

  public

  def create(user_info)
    firstname = user_info[:firstname] || user_info['firstname']
    lastname = user_info[:lastname] || user_info['lastname']
    age = user_info[:age] || user_info['age']
    password = user_info[:password] || user_info['password']
    email = user_info[:email] || user_info['email']

    @db.execute(
      "INSERT INTO users (firstname, lastname, age, password, email) VALUES (?, ?, ?, ?, ?)",
      [firstname, lastname, age, password, email]
    )
    
    @db.last_insert_row_id
  end

  def find(user_id)
    result = @db.execute("SELECT * FROM users WHERE id = ?", [user_id])
    return nil if result.empty?
    result.first
  end

  def all
    users = @db.execute("SELECT * FROM users")
    users_hash = {}
    users.each do |user|
      users_hash[user['id']] = user
    end
    users_hash
  end

  def update(user_id, attribute, value)
    @db.execute("UPDATE users SET #{attribute} = ? WHERE id = ?", [value, user_id])
    find(user_id)
  end

  def destroy(user_id)
    @db.execute("DELETE FROM users WHERE id = ?", [user_id])
  end
end