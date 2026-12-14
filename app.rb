require 'webrick'
require 'cgi'

server = WEBrick::HTTPServer.new(
  Port: (ENV['PORT'] || 8000).to_i,
  BindAddress: '0.0.0.0'
)

# Page 1: Login
server.mount_proc '/' do |req, res|
  res['Content-Type'] = 'text/html'
  res.body = <<~HTML
    <h1>Login Page</h1>
    <form action="/register" method="get">
      Username: <input name="username"><br><br>
      Password: <input type="password" name="password"><br><br>
      <input type="submit" value="Login">
    </form>
  HTML
end

# Page 2: Registration
server.mount_proc '/register' do |req, res|
  res['Content-Type'] = 'text/html'
  res.body = <<~HTML
    <h1>Registration Page</h1>
    <form action="/submit" method="post">
      Name: <input name="name"><br><br>
      Email: <input name="email"><br><br>
      Password: <input type="password" name="password"><br><br>
      <input type="submit" value="Register">
    </form>
  HTML
end

# Page 3: Submit
server.mount_proc '/submit' do |req, res|
  data = req.query
  name = CGI.escapeHTML(data['name'].to_s)

  res['Content-Type'] = 'text/html'
  res.body = <<~HTML
    <h1>Submission Successful</h1>
    <p>Hello, #{name}!</p>
    <a href="/welcome">Continue</a>
  HTML
end

# Page 4: Welcome
server.mount_proc '/welcome' do |req, res|
  res['Content-Type'] = 'text/html'
  res.body = <<~HTML
    <h1>Welcome!</h1>
    <h2>Your registration is successful.</h2>
  HTML
end

trap('INT') { server.shutdown }
server.start
