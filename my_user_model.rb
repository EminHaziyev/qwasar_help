require 'sqlite3'

class User
  attr_reader :id, :firstname, :lastname, :age, :password, :email

  def initialize(attrs = {})
    @id = attrs[:id]
    @firstname = attrs[:firstname]
    @lastname = attrs[:lastname]
    @age = attrs[:age]
    @password = attrs[:password]
    @email = attrs[:email]
  end

  def self.db
    @db ||= begin
      db = SQLite3::Database.new("db.sql")
      db.execute <<-SQL
        CREATE TABLE IF NOT EXISTS users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          firstname TEXT,
          lastname TEXT,
          age INTEGER,
          password TEXT,
          email TEXT
        );
      SQL
      db
    end
  end

  def self.create(user_info)
    db.execute("INSERT INTO users (firstname, lastname, age, password, email) VALUES (?, ?, ?, ?, ?)",
               user_info[:firstname], user_info[:lastname], user_info[:age], user_info[:password], user_info[:email])
    id = db.last_insert_row_id
    find(id)
  end

  def self.find(user_id)
    row = db.get_first_row("SELECT * FROM users WHERE id = ?", user_id)
    return nil unless row
    new(id: row[0], firstname: row[1], lastname: row[2], age: row[3], password: row[4], email: row[5])
  end

  def self.all
    db.execute("SELECT * FROM users").map do |row|
      new(id: row[0], firstname: row[1], lastname: row[2], age: row[3], password: row[4], email: row[5])
    end
  end

  def self.update(user_id, attribute, value)
    db.execute("UPDATE users SET #{attribute} = ? WHERE id = ?", value, user_id)
    find(user_id)
  end

  def self.destroy(user_id)
    db.execute("DELETE FROM users WHERE id = ?", user_id)
  end
end
