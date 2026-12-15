
require 'webrick'
require 'cgi'

PORT = ENV.fetch('PORT', '3000').to_i

def esc(value)
  CGI.escapeHTML(value.to_s)
end

def layout(title, content)
  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>#{title} | Smart Web Portal</title>
      <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }

        body {
          font-family: Arial, sans-serif;
          background: linear-gradient(135deg,#667eea,#764ba2,#f093fb);
          color: #292943;
          min-height: 100vh;
          transition: .3s;
        }

        body.dark {
          background: linear-gradient(135deg,#111827,#312e81,#581c87);
          color: white;
        }

        nav {
          display: flex;
          justify-content: space-between;
          align-items: center;
          padding: 20px 7%;
          background: rgba(255,255,255,.94);
          flex-wrap: wrap;
          gap: 15px;
        }

        .logo {
          font-size: 23px;
          font-weight: bold;
          color: #6941c6;
        }

        nav a {
          text-decoration: none;
          color: #51358e;
          font-weight: bold;
          margin: 0 10px;
        }

        nav a:hover { color: #ec4899; }

        .theme {
          border: 0;
          border-radius: 20px;
          padding: 10px 15px;
          background: #6941c6;
          color: white;
          cursor: pointer;
        }

        .hero {
          text-align: center;
          padding: 85px 20px;
          color: white;
        }

        .hero h1 {
          font-size: clamp(34px,6vw,58px);
          margin-bottom: 20px;
        }

        .hero p {
          font-size: 18px;
          line-height: 1.7;
          max-width: 700px;
          margin: auto;
        }

        .btn {
          display: inline-block;
          padding: 14px 27px;
          margin: 20px 7px 0;
          border-radius: 30px;
          border: none;
          background: linear-gradient(90deg,#ff6b9d,#7c4dff);
          color: white;
          text-decoration: none;
          font-weight: bold;
          cursor: pointer;
          font-size: 15px;
          transition: .3s;
        }

        .btn:hover {
          transform: translateY(-4px);
          box-shadow: 0 8px 20px #3335;
        }

        .section {
          background: rgba(255,255,255,.96);
          color: #333;
          padding: 55px 7%;
          text-align: center;
        }

        .section h2 {
          color: #6941c6;
          font-size: 30px;
          margin-bottom: 20px;
        }

        .cards {
          display: grid;
          grid-template-columns: repeat(auto-fit,minmax(210px,1fr));
          gap: 22px;
          margin-top: 30px;
        }

        .card {
          background: white;
          padding: 28px 20px;
          border-radius: 18px;
          box-shadow: 0 8px 25px #3332;
          transition: .3s;
        }

        .card:hover { transform: translateY(-7px); }

        .card .emoji { font-size: 40px; }
        .card h3 { color: #6941c6; margin: 15px 0; }
        .card p { line-height: 1.6; color: #555; }

        .form-box {
          width: 92%;
          max-width: 480px;
          margin: 50px auto;
          padding: 35px;
          border-radius: 25px;
          background: rgba(255,255,255,.97);
          box-shadow: 0 15px 45px #2224;
          color: #333;
        }

        .form-box h1 {
          color: #6941c6;
          text-align: center;
          margin-bottom: 12px;
        }

        .form-box .subtitle {
          text-align: center;
          color: #777;
          margin-bottom: 25px;
        }

        label {
          display: block;
          font-weight: bold;
          margin: 13px 0 7px;
          color: #493477;
        }

        input, select {
          width: 100%;
          padding: 13px;
          border: 1px solid #ddd;
          border-radius: 10px;
          font-size: 15px;
          outline: none;
          background: white;
        }

        input:focus, select:focus {
          border-color: #805ad5;
          box-shadow: 0 0 0 3px #805ad522;
        }

        .form-box button {
          width: 100%;
          margin-top: 22px;
        }

        .form-box .bottom {
          text-align: center;
          margin-top: 22px;
          line-height: 1.8;
        }

        .form-box a { color: #6941c6; font-weight: bold; }

        .password-row {
          display: flex;
          align-items: center;
          gap: 8px;
          margin-top: 10px;
          font-size: 14px;
        }

        .password-row input {
          width: auto;
        }

        .profile {
          max-width: 850px;
          width: 92%;
          margin: 50px auto;
          padding: 35px;
          background: white;
          border-radius: 25px;
          color: #333;
          text-align: center;
          box-shadow: 0 15px 40px #2224;
        }

        .profile h1 { color: #6941c6; margin-bottom: 12px; }

        .profile-icon { font-size: 65px; }

        .details {
          display: grid;
          grid-template-columns: repeat(auto-fit,minmax(190px,1fr));
          gap: 15px;
          margin-top: 25px;
          text-align: left;
        }

        .detail {
          background: #f2edff;
          border-radius: 12px;
          padding: 18px;
          overflow-wrap: anywhere;
        }

        .detail strong {
          display: block;
          color: #6941c6;
          margin-bottom: 8px;
        }

        footer {
          padding: 28px;
          text-align: center;
          color: white;
          line-height: 1.8;
        }

        .notice {
          background: #fff0d9;
          color: #754900;
          padding: 12px;
          border-radius: 10px;
          margin: 15px 0;
        }

        body.dark nav { background: #1f2937; }
        body.dark nav a { color: #ddd6fe; }
        body.dark .logo { color: #c4b5fd; }
        body.dark .section { background: #1f2937; color: white; }
        body.dark .section h2 { color: #c4b5fd; }
        body.dark .card { background: #374151; color: white; }
        body.dark .card p { color: #ddd; }
        body.dark .card h3 { color: #c4b5fd; }

        @media(max-width:600px) {
          nav { justify-content: center; text-align: center; }
          nav a { display: inline-block; margin: 7px; }
          .hero { padding: 60px 15px; }
          .form-box { padding: 25px 20px; }
          .profile { padding: 25px 18px; }
        }
      </style>
    </head>

    <body>
      <nav>
        <div class="logo">✦ Smart Web Portal</div>
        <div>
          <a href="/">Home</a>
          <a href="/login">Login</a>
          <a href="/register">Register</a>
          <a href="/#about">About</a>
          <a href="/#contact">Contact</a>
        </div>
        <button class="theme" onclick="document.body.classList.toggle('dark')">
          🌙 Theme
        </button>
      </nav>

      #{content}

      <footer>
        <h3>✦ Smart Web Portal</h3>
        <p>Designed with Ruby and WEBrick</p>
        <p>© 2026 Smart Web Portal. All Rights Reserved.</p>
      </footer>

      <script>
        function togglePassword(id) {
          const field = document.getElementById(id);
          if (field) {
            field.type = field.type === 'password' ? 'text' : 'password';
          }
        }
      </script>
    </body>
    </html>
  HTML
end

def home_page
  <<~HTML
    <section class="hero">
      <h1>Welcome to Smart Web Portal ✨</h1>
      <p>
        Discover a beautiful digital experience.
        Create your account, explore our services
        and enjoy a simple and friendly website.
      </p>
      <a class="btn" href="/register">Create Account →</a>
      <a class="btn" href="/login">Login Now</a>
    </section>

    <section class="section" id="about">
      <h2>About Our Website</h2>
      <p>
        Smart Web Portal is a simple web application
        designed to demonstrate registration, login
        and user information management using Ruby.
      </p>

      <div class="cards">
        <div class="card">
          <div class="emoji">🌟</div>
          <h3>Our Mission</h3>
          <p>Provide a simple and attractive online experience.</p>
        </div>

        <div class="card">
          <div class="emoji">🎯</div>
          <h3>Our Goal</h3>
          <p>Make website navigation easy and user-friendly.</p>
        </div>

        <div class="card">
          <div class="emoji">💡</div>
          <h3>Our Vision</h3>
          <p>Demonstrate modern web design with Ruby programming.</p>
        </div>
      </div>
    </section>

    <section class="section">
      <h2>Our Features</h2>
      <div class="cards">
        <div class="card">
          <div class="emoji">🔐</div>
          <h3>Login System</h3>
          <p>Interactive login form design.</p>
        </div>
        <div class="card">
          <div class="emoji">📝</div>
          <h3>Registration</h3>
          <p>Simple account registration form.</p>
        </div>
        <div class="card">
          <div class="emoji">📱</div>
          <h3>Responsive Design</h3>
          <p>Works on mobile phones and computers.</p>
        </div>
        <div class="card">
          <div class="emoji">🎨</div>
          <h3>Beautiful UI</h3>
          <p>Colorful backgrounds and modern cards.</p>
        </div>
      </div>
    </section>

    <section class="section" id="contact">
      <h2>Contact Us</h2>
      <p>Have a question? We would love to hear from you.</p>
      <p>📧 Email: support@example.com</p>
      <p>🌐 Website: Smart Web Portal</p>
      <a class="btn" href="/register">Join Us Today</a>
    </section>
  HTML
end

def login_page
  <<~HTML
    <div class="form-box">
      <h1>Welcome Back! 👋</h1>
      <p class="subtitle">Login to your account</p>

      <form action="/login" method="post">
        <label>Username</label>
        <input type="text" name="username"
               placeholder="Enter your username" required>

        <label>Password</label>
        <input id="loginpass" type="password" name="password"
               placeholder="Enter your password" required>

        <div class="password-row">
          <input type="checkbox" onchange="togglePassword('loginpass')">
          Show Password
        </div>

        <div class="password-row">
          <input type="checkbox" name="remember" value="yes">
          Remember Me
        </div>

        <button class="btn" type="submit">Login Now →</button>
      </form>

      <div class="bottom">
        Don't have an account?
        <a href="/register">Create Account</a>
        <br>
        <a href="/">← Back to Home</a>
      </div>
    </div>
  HTML
end

def register_page
  <<~HTML
    <div class="form-box">
      <h1>Create Account ✨</h1>
      <p class="subtitle">Join our Smart Web Portal</p>

      <form action="/register" method="post">
        <label>Full Name</label>
        <input type="text" name="fullname"
               placeholder="Enter your full name" required>

        <label>Email Address</label>
        <input type="email" name="email"
               placeholder="Enter your email" required>

        <label>Mobile Number</label>
        <input type="tel" name="mobile"
               pattern="[0-9]{10}"
               placeholder="10-digit mobile number" required>

        <label>Date of Birth</label>
        <input type="date" name="dob" required>

        <label>Gender</label>
        <select name="gender" required>
          <option value="">Select Gender</option>
          <option>Male</option>
          <option>Female</option>
          <option>Other</option>
          <option>Prefer not to say</option>
        </select>

        <label>Username</label>
        <input type="text" name="username"
               placeholder="Create username" required>

        <label>Password</label>
        <input id="regpass" type="password" name="password"
               minlength="6" placeholder="Create password" required>

        <div class="password-row">
          <input type="checkbox" onchange="togglePassword('regpass')">
          Show Password
        </div>

        <label>Confirm Password</label>
        <input id="confirmpass" type="password"
               name="confirm_password" minlength="6"
               placeholder="Confirm password" required>

        <button class="btn" type="submit">Register Now →</button>
      </form>

      <div class="bottom">
        Already have an account?
        <a href="/login">Login Here</a>
        <br>
        <a href="/">← Back to Home</a>
      </div>
    </div>
  HTML
end

def welcome_page(name, email, mobile, username, dob, gender, message)
  <<~HTML
    <div class="profile">
      <div class="profile-icon">🎉</div>
      <h1>Congratulations, #{esc(name)}!</h1>
      <h2>Welcome to Smart Web Portal</h2>
      <p style="margin-top:15px">#{esc(message)}</p>

      <h2 style="margin-top:35px">Your Profile Details</h2>

      <div class="details">
        <div class="detail">
          <strong>👤 Full Name</strong>
          #{esc(name)}
        </div>
        <div class="detail">
          <strong>📧 Email Address</strong>
          #{esc(email.empty? ? 'Not provided' : email)}
        </div>
        <div class="detail">
          <strong>📱 Mobile Number</strong>
          #{esc(mobile.empty? ? 'Not provided' : mobile)}
        </div>
        <div class="detail">
          <strong>🆔 Username</strong>
          #{esc(username)}
        </div>
        <div class="detail">
          <strong>🎂 Date of Birth</strong>
          #{esc(dob.empty? ? 'Not provided' : dob)}
        </div>
        <div class="detail">
          <strong>⚧ Gender</strong>
          #{esc(gender.empty? ? 'Not provided' : gender)}
        </div>
      </div>

      <div class="cards">
        <div class="card">
          <div class="emoji">🌟</div>
          <h3>Account</h3>
          <p>Form submitted successfully.</p>
        </div>
        <div class="card">
          <div class="emoji">💻</div>
          <h3>Portal</h3>
          <p>Enjoy exploring our website.</p>
        </div>
      </div>

      <a class="btn" href="/">Go to Home</a>
      <a class="btn" href="/login">Logout</a>
    </div>
  HTML
end

server = WEBrick::HTTPServer.new(
  Port: PORT,
  BindAddress: '0.0.0.0',
  AccessLog: [],
  Logger: WEBrick::Log.new($stderr, WEBrick::Log::WARN)
)

server.mount_proc('/') do |req, res|
  res['Content-Type'] = 'text/html; charset=utf-8'

  path = req.path
  method = req.request_method

  if path == '/' && method == 'GET'
    res.body = layout('Home', home_page)

  elsif path == '/login' && method == 'GET'
    res.body = layout('Login', login_page)

  elsif path == '/register' && method == 'GET'
    res.body = layout('Registration', register_page)

  elsif path == '/login' && method == 'POST'
    data = CGI.parse(req.body || '')
    username = data['username'].to_a.first.to_s.strip

    if username.empty? || data['password'].to_a.first.to_s.empty?
      res.status = 400
      res.body = layout('Login Error', '<div class="form-box"><h1>Missing Details</h1><p>Please enter username and password.</p><a class="btn" href="/login">Try Again</a></div>')
    else
      content = welcome_page(
        username, '', '', username, '', '',
        'Your login form was submitted successfully!'
      )
      res.body = layout('Welcome', content)
    end

  elsif path == '/register' && method == 'POST'
    data = CGI.parse(req.body || '')

    name = data['fullname'].to_a.first.to_s.strip
    email = data['email'].to_a.first.to_s.strip
    mobile = data['mobile'].to_a.first.to_s.strip
    dob = data['dob'].to_a.first.to_s.strip
    gender = data['gender'].to_a.first.to_s.strip
    username = data['username'].to_a.first.to_s.strip
    password = data['password'].to_a.first.to_s
    confirm = data['confirm_password'].to_a.first.to_s

    if [name, email, mobile, dob, gender, username, password].any?(&:empty?)
      res.status = 400
      res.body = layout('Registration Error',
        '<div class="form-box"><h1>Missing Details</h1><p>Please complete all required fields.</p><a class="btn" href="/register">Try Again</a></div>')

    elsif password.length < 6 || password != confirm
      res.status = 400
      res.body = layout('Registration Error',
        '<div class="form-box"><h1>Password Error</h1><p>Passwords must match and contain at least 6 characters.</p><a class="btn" href="/register">Try Again</a></div>')

    else
      content = welcome_page(
        name, email, mobile, username, dob, gender,
        'Your registration was submitted successfully!'
      )
      res.body = layout('Welcome', content)
    end

  else
    res.status = 404
    res.body = layout('Not Found',
      '<div class="form-box"><h1>404 - Page Not Found</h1><p>The page you requested does not exist.</p><a class="btn" href="/">Back Home</a></div>')
  end
end

trap('INT') { server.shutdown }
server.start


