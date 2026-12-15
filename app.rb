
require 'webrick'
require 'cgi'
require 'uri'

PORT = ENV.fetch('PORT', 3000).to_i

def page(title, content)
  <<~HTML
    <!DOCTYPE html>
    <html>
    <head>
      <title>#{title}</title>
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <style>
        * { box-sizing: border-box; }
        body {
          margin: 0;
          font-family: Arial, sans-serif;
          background: linear-gradient(135deg, #667eea, #764ba2, #f093fb);
          min-height: 100vh;
          color: #333;
        }
        nav {
          background: rgba(255,255,255,0.95);
          padding: 18px;
          text-align: center;
        }
        nav a {
          text-decoration: none;
          color: #6038a5;
          font-weight: bold;
          margin: 0 12px;
        }
        .container {
          width: 90%;
          max-width: 450px;
          margin: 55px auto;
          padding: 35px;
          background: white;
          border-radius: 20px;
          box-shadow: 0 12px 35px rgba(0,0,0,0.2);
          text-align: center;
        }
        h1 { color: #6741a5; }
        p { line-height: 1.6; }
        input {
          width: 100%;
          padding: 14px;
          margin: 10px 0;
          border: 1px solid #ddd;
          border-radius: 10px;
          font-size: 15px;
        }
        button, .btn {
          display: inline-block;
          background: linear-gradient(90deg,#667eea,#764ba2);
          color: white;
          padding: 14px 25px;
          border: none;
          border-radius: 10px;
          cursor: pointer;
          text-decoration: none;
          font-weight: bold;
          margin-top: 12px;
        }
        button:hover, .btn:hover {
          opacity: 0.85;
          transform: scale(1.03);
        }
        .links { margin-top: 20px; }
        .links a { color: #6741a5; }
        footer {
          text-align: center;
          color: white;
          padding: 20px;
        }
      </style>
    </head>
    <body>
      <nav>
        <a href="/">Home</a>
        <a href="/login">Login</a>
        <a href="/register">Register</a>
      </nav>
      #{content}
      <footer>Ruby CGI Project | Created with ❤️</footer>
    </body>
    </html>
  HTML
end

server = WEBrick::HTTPServer.new(
  Port: PORT,
  BindAddress: '0.0.0.0'
)

server.mount_proc('/') do |req, res|
  res['Content-Type'] = 'text/html; charset=utf-8'

  path = req.path

  if path == '/'
    content = <<~HTML
      <div class="container">
        <h1>Welcome to Our Website</h1>
        <p>Explore our beautiful Ruby CGI web application.</p>
        <a class="btn" href="/login">Get Started</a>
        <div class="links">
          <p>New user? <a href="/register">Create Account</a></p>
        </div>
      </div>
    HTML

  elsif path == '/login'
    content = <<~HTML
      <div class="container">
        <h1>Welcome Back!</h1>
        <p>Please login to continue.</p>
        <form action="/submit" method="post">
          <input type="text" name="username"
                 placeholder="Enter Username" required>
          <input type="password" name="password"
                 placeholder="Enter Password" required>
          <button type="submit">Login</button>
        </form>
        <div class="links">
          <p>Don't have an account?
          <a href="/register">Register Now</a></p>
        </div>
      </div>
    HTML

  elsif path == '/register'
    content = <<~HTML
      <div class="container">
        <h1>Create Account</h1>
        <p>Join us today!</p>
        <form action="/register-submit" method="post">
          <input type="text" name="fullname"
                 placeholder="Full Name" required>
          <input type="email" name="email"
                 placeholder="Email Address" required>
          <input type="text" name="username"
                 placeholder="Username" required>
          <input type="password" name="password"
                 placeholder="Create Password" required>
          <button type="submit">Register</button>
        </form>
        <div class="links">
          <a href="/login">Already have an account? Login</a>
        </div>
      </div>
    HTML

  elsif path == '/submit' && req.request_method == 'POST'
    data = CGI.parse(req.body || '')
    username = CGI.escapeHTML(data['username'].to_a.first.to_s)
    content = <<~HTML
      <div class="container">
        <h1>Login Submitted!</h1>
        <p>Hello, #{username}!</p>
        <p>Your login form was received successfully.</p>
        <a class="btn" href="/welcome">Continue</a>
      </div>
    HTML

  elsif path == '/register-submit' && req.request_method == 'POST'
    data = CGI.parse(req.body || '')
    name = CGI.escapeHTML(data['fullname'].to_a.first.to_s)
    content = <<~HTML
      <div class="container">
        <h1>Registration Successful!</h1>
        <p>Welcome, #{name}!</p>
        <p>Your registration form was received.</p>
        <a class="btn" href="/login">Go to Login</a>
      </div>
    HTML

  elsif path == '/welcome'
    content = <<~HTML
      <div class="container">
        <h1>🎉 Welcome!</h1>
        <p>You have reached the welcome page.</p>
        <p>Thank you for visiting our Ruby CGI project.</p>
        <a class="btn" href="/">Back to Home</a>
      </div>
    HTML

  else
    content = '<div class="container"><h1>404 - Page Not Found</h1><a class="btn" href="/">Home</a></div>'
    res.status = 404
  end

  res.body = page('Ruby CGI Project', content)
end

trap('INT') { server.shutdown }
server.start

