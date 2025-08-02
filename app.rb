require 'sinatra'
require 'json'
require_relative 'my_user_model'

# Enable sessions
enable :sessions

# Set views directory
set :views, './views'

# Bind to all interfaces and set port
set :bind, '0.0.0.0'
set :port, 8080

# Helper method to check if user is logged in
def logged_in?
  !session[:user_id].nil?
end

# Helper method to get current user
def current_user
  return nil unless logged_in?
  User.find(session[:user_id])
end

# Helper method to remove password from user hash or object
def sanitize_user(user)
  return nil if user.nil?
  if user.is_a?(Hash)
    user_copy = user.dup
    user_copy.delete('password')
    user_copy
  else
    # User object
    {
      'id' => user.id,
      'firstname' => user.firstname,
      'lastname' => user.lastname, 
      'age' => user.age,
      'email' => user.email
    }
  end
end

# GET / - Render HTML page with all users
get '/' do
  users_hash = User.all
  @users = users_hash.values
  erb :index
end

# GET /users - Return all users without passwords
get '/users' do
  content_type :json
  users = User.all
  sanitized_users = {}
  users.each do |id, user|
    sanitized_users[id] = sanitize_user(user)
  end
  sanitized_users.to_json
end

# POST /users - Create a new user
post '/users' do
  content_type :json
  
  user_info = {
    firstname: params[:firstname],
    lastname: params[:lastname],
    age: params[:age].to_i,
    password: params[:password],
    email: params[:email]
  }
  
  created_user = User.create(user_info)
  
  sanitize_user(created_user).to_json
end

# POST /sign_in - Sign in user with email and password
post '/sign_in' do
  content_type :json
  
  email = params[:email]
  password = params[:password]
  
  # Find user by email and password
  users = User.all
  found_user = nil
  
  users.each do |id, user|
    if user.email == email && user.password == password
      found_user = user
      break
    end
  end
  
  if found_user
    session[:user_id] = found_user.id
    sanitize_user(found_user).to_json
  else
    status 401
    { error: 'Invalid credentials' }.to_json
  end
end

# PUT /users - Update current user's password (requires login)
put '/users' do
  content_type :json
  
  unless logged_in?
    status 401
    return { error: 'Not logged in' }.to_json
  end
  
  new_password = params[:password]
  updated_user = User.update(session[:user_id], 'password', new_password)
  
  sanitize_user(updated_user).to_json
end

# DELETE /sign_out - Sign out current user (requires login)
delete '/sign_out' do
  unless logged_in?
    status 401
    return
  end
  
  session[:user_id] = nil
  status 204
end

# DELETE /users - Sign out and delete current user (requires login)
delete '/users' do
  unless logged_in?
    status 401
    return
  end
  
  user_id = session[:user_id]
  session[:user_id] = nil
  User.destroy(user_id)
  
  status 204
end