require 'sqlite3'

class User
  attr_accessor :id, :firstname, :lastname, :age, :password, :email

  @@db = nil

  
  def initialize(id: nil, firstname:, lastname:, age:, password:, email:)
    @id = id
    @firstname = firstname
    @lastname = lastname
    @age = age
    @password = password
    @email = email
  end

  
  def self.set_db(database)
    @@db = database
    @@db.results_as_hash = true
    
    def @@db.query(sql)
        self.execute(sql)
    end

    @@db.execute <<-SQL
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

  def self.ensure_db
    return unless @@db.nil?

    require 'fileutils'
    FileUtils.mkdir_p('db') unless Dir.exist?('db')
    @@db = SQLite3::Database.new('db/db.sql')
    @@db.results_as_hash = true
    create_table_if_not_exists
  end

  def self.create_table_if_not_exists
    @@db.execute <<-SQL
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
    ensure_db

    firstname = user_info[:firstname] || user_info['firstname']
    lastname = user_info[:lastname] || user_info['lastname']
    age = user_info[:age] || user_info['age']
    password = user_info[:password] || user_info['password']
    email = user_info[:email] || user_info['email']

    @@db.execute(
      "INSERT INTO users (firstname, lastname, age, password, email) VALUES (?, ?, ?, ?, ?)",
      [firstname, lastname, age, password, email]
    )

    id = @@db.last_insert_row_id
    User.new(id: id, firstname: firstname, lastname: lastname, age: age, password: password, email: email)
  end

  def self.find(user_id)
    ensure_db
    result = @@db.execute("SELECT * FROM users WHERE id = ?", [user_id])
    return nil if result.empty?

    data = result.first
    User.new(
      id: data['id'],
      firstname: data['firstname'],
      lastname: data['lastname'],
      age: data['age'],
      password: data['password'],
      email: data['email']
    )
  end

  def self.all
    ensure_db
    users = @@db.execute("SELECT * FROM users")
    users.each_with_object({}) do |user, hash|
      hash[user['id']] = User.new(
        id: user['id'],
        firstname: user['firstname'],
        lastname: user['lastname'],
        age: user['age'],
        password: user['password'],
        email: user['email']
      )
    end
  end

  def self.update(user_id, attribute, value)
    ensure_db
    valid_attributes = %w[firstname lastname age password email]
    raise "Invalid attribute: #{attribute}" unless valid_attributes.include?(attribute.to_s)

    @@db.execute("UPDATE users SET #{attribute} = ? WHERE id = ?", [value, user_id])
    find(user_id)
  end

  def self.destroy(user_id)
    ensure_db
    @@db.execute("DELETE FROM users WHERE id = ?", [user_id])
  end
end
