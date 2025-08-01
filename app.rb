require "sinatra"
require "json"
require_relative "my_user_model"

enable :sessions

user_model = User.new

get "/" do
    send_file File.join(settings.views, "index.html")
end

get "/users" do
    content_type :json
    users = user_model.all.map {|u| u.reject {|k, _| k=="password"}}
    users.to_json
end



post "/users" do
    content_type :json
    user_info = {
        firstname: params[:firstname],
        lastname: params[:lastname],
        password: params[:password],
        age: params[:age],
        email: params[:email]
    }
    id = user_model.create(user_info)
    user_model.find(id).reject{|k, _| k == "password"}.to_json
end
post "/sign_in" do
    content_type :json
    user = user_model.all.find{ |u| u[:email] == params[:email] && u[:password] == params[:password] }
    if user
        session[:user_id] = user[:id]
        user.reject{|k, _| k=="password"}.to_json
    else
        status 401
        {error: "invalid password or email"}.to_json
    end
end

put "/users" do
    content_type :json
    halt 401 unless session[:user_id]
    new_pass = params[:password]
    updated_user = user_model.update(session[:user_id], "password", new_pass)
    updated_user.reject{|k,_| k == "password"}.to_json
end


delete '/sign_out' do
    session.clear
    status 204
end


delete "/users" do 
    content_type :json
    halt 401 unless session[:user_id]
    user_model.destroy(session[:user_id])
    session.clear
    status 204
end

set :views, "./views"
set :bind, "0.0.0.0"
set :port, 8080
