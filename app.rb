
require 'webrick'
require 'cgi'
require 'csv'

PORT = 3000
FILE = 'students.csv'

# Create CSV database if it does not exist
unless File.exist?(FILE)
  CSV.open(FILE, 'w') do |csv|
    csv << %w[id name roll email department year phone]
  end
end

def esc(value)
  CGI.escapeHTML(value.to_s)
end

def students
  CSV.read(FILE, headers: true).map(&:to_h)
end

def save_student(data)
  CSV.open(FILE, 'a') do |csv|
    csv << data
  end
end

def layout(title, content)
  <<~HTML
  <!DOCTYPE html>
  <html>
  <head>
    <title>#{esc(title)} | Student Portal</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
      * {
        box-sizing: border-box;
        margin: 0;
        padding: 0;
      }

      body {
        font-family: Arial, sans-serif;
        background: linear-gradient(135deg,#667eea,#764ba2,#f093fb);
        min-height: 100vh;
        color: #333;
      }

      nav {
        background: white;
        padding: 20px 5%;
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 15px;
        box-shadow: 0 4px 15px #0002;
      }

      .logo {
        font-size: 23px;
        font-weight: bold;
        color: #7041c6;
      }

      nav a {
        text-decoration: none;
        color: #57358d;
        font-weight: bold;
        margin: 7px;
      }

      nav a:hover {
        color: #ed489c;
      }

      .hero {
        text-align: center;
        padding: 75px 15px;
        color: white;
      }

      .hero h1 {
        font-size: clamp(32px,6vw,52px);
        margin-bottom: 20px;
      }

      .hero p {
        font-size: 18px;
        line-height: 1.7;
      }

      .btn {
        display: inline-block;
        background: linear-gradient(90deg,#ff5f9e,#7041c6);
        padding: 13px 23px;
        border: none;
        border-radius: 25px;
        color: white;
        text-decoration: none;
        font-weight: bold;
        cursor: pointer;
        margin: 8px 4px;
      }

      .btn:hover {
        opacity: .85;
        transform: translateY(-2px);
      }

      .section {
        background: #f8f7ff;
        padding: 45px 6%;
        text-align: center;
      }

      .section h2 {
        color: #7041c6;
        margin-bottom: 25px;
      }

      .cards {
        display: grid;
        grid-template-columns: repeat(auto-fit,minmax(190px,1fr));
        gap: 22px;
        margin-top: 25px;
      }

      .card {
        background: white;
        padding: 28px 18px;
        border-radius: 18px;
        box-shadow: 0 8px 25px #0002;
      }

      .card .emoji {
        font-size: 42px;
      }

      .card h3 {
        color: #7041c6;
        margin: 13px 0;
      }

      .card p {
        color: #666;
        line-height: 1.6;
      }

      .number {
        font-size: 35px;
        font-weight: bold;
        color: #7041c6;
        margin: 10px;
      }

      .form-box {
        width: 92%;
        max-width: 550px;
        margin: 45px auto;
        padding: 32px;
        background: white;
        border-radius: 22px;
        box-shadow: 0 15px 40px #0003;
      }

      .form-box h1 {
        text-align: center;
        color: #7041c6;
        margin-bottom: 25px;
      }

      label {
        display: block;
        margin: 15px 0 7px;
        font-weight: bold;
        color: #57358d;
      }

      input, select {
        width: 100%;
        padding: 13px;
        border: 1px solid #ddd;
        border-radius: 9px;
        font-size: 15px;
      }

      input:focus, select:focus {
        outline: none;
        border-color: #7041c6;
        box-shadow: 0 0 0 3px #7041c622;
      }

      .form-box button {
        width: 100%;
        margin-top: 22px;
      }

      .table-box {
        width: 94%;
        margin: 40px auto;
        padding: 25px;
        background: white;
        border-radius: 18px;
        overflow-x: auto;
      }

      .table-box h1 {
        text-align: center;
        color: #7041c6;
        margin-bottom: 25px;
      }

      table {
        width: 100%;
        border-collapse: collapse;
        min-width: 750px;
      }

      th {
        background: #7041c6;
        color: white;
      }

      th, td {
        padding: 14px;
        text-align: center;
        border-bottom: 1px solid #eee;
      }

      tr:nth-child(even) {
        background: #f4f0ff;
      }

      .delete {
        background: #ef4444;
        color: white;
        padding: 8px 12px;
        border: none;
        border-radius: 8px;
        cursor: pointer;
      }

      .message {
        text-align: center;
        background: #dcfce7;
        color: #166534;
        padding: 15px;
        margin: 20px auto;
        width: 90%;
        border-radius: 10px;
      }

      footer {
        text-align: center;
        padding: 28px;
        color: white;
        line-height: 1.8;
      }

      @media(max-width:600px) {
        nav {
          justify-content: center;
          text-align: center;
        }

        nav a {
          display: inline-block;
        }

        .form-box {
          padding: 23px 18px;
        }

        .hero {
          padding: 55px 15px;
        }
      }
    </style>
  </head>

  <body>
    <nav>
      <div class="logo">🎓 Student Portal</div>
      <div>
        <a href="/">Home</a>
        <a href="/add">Add Student</a>
        <a href="/students">Students</a>
        <a href="/search">Search</a>
        <a href="/about">About</a>
        <a href="/contact">Contact</a>
      </div>
    </nav>

    #{content}

    <footer>
      <h3>🎓 Student Management Portal</h3>
      <p>Developed using Ruby and WEBrick</p>
      <p>© 2026 Student Portal. All Rights Reserved.</p>
    </footer>
  </body>
  </html>
  HTML
end

# HOME PAGE - PAGE 1
def home_page
  total = students.length
  departments = students.map { |s| s['department'] }.uniq.length

  <<~HTML
    <section class="hero">
      <h1>Welcome to Student Portal 🎓</h1>
      <p>
        Manage student information easily.
        Register students, view records and
        search academic details in one place.
      </p>
      <br>
      <a class="btn" href="/add">+ Add Student</a>
      <a class="btn" href="/students">View Students</a>
    </section>

    <section class="section">
      <h2>📊 Portal Dashboard</h2>
      <div class="cards">
        <div class="card">
          <div class="emoji">👨‍🎓</div>
          <h3>Total Students</h3>
          <div class="number">#{total}</div>
        </div>

        <div class="card">
          <div class="emoji">🏫</div>
          <h3>Departments</h3>
          <div class="number">#{departments}</div>
        </div>

        <div class="card">
          <div class="emoji">📝</div>
          <h3>Registration</h3>
          <p>Register new students easily.</p>
        </div>

        <div class="card">
          <div class="emoji">🔍</div>
          <h3>Student Search</h3>
          <p>Find student information quickly.</p>
        </div>
      </div>
    </section>

    <section class="section">
      <h2>✨ Our Main Features</h2>
      <div class="cards">
        <div class="card">
          <div class="emoji">📋</div>
          <h3>Student Records</h3>
          <p>Maintain student details in one place.</p>
        </div>
        <div class="card">
          <div class="emoji">🔐</div>
          <h3>Easy Management</h3>
          <p>Simple and user-friendly interface.</p>
        </div>
        <div class="card">
          <div class="emoji">📱</div>
          <h3>Responsive Design</h3>
          <p>Access the portal from mobile and laptop.</p>
        </div>
      </div>
    </section>
  HTML
end

# ADD STUDENT PAGE - PAGE 2
def add_page
  <<~HTML
    <div class="form-box">
      <h1>📝 Student Registration</h1>

      <form action="/add" method="post">

        <label>Student Full Name</label>
        <input type="text" name="name"
          placeholder="Enter student name" required>

        <label>Roll Number</label>
        <input type="text" name="roll"
          placeholder="Enter roll number" required>

        <label>Email Address</label>
        <input type="email" name="email"
          placeholder="Enter email" required>

        <label>Department</label>
        <select name="department" required>
          <option value="">Select Department</option>
          <option>CSE</option>
          <option>CSE-AI</option>
          <option>ECE</option>
          <option>EEE</option>
          <option>IT</option>
          <option>Mechanical</option>
          <option>Civil</option>
        </select>

        <label>Academic Year</label>
        <select name="year" required>
          <option value="">Select Year</option>
          <option>1st Year</option>
          <option>2nd Year</option>
          <option>3rd Year</option>
          <option>4th Year</option>
        </select>

        <label>Mobile Number</label>
        <input type="tel" name="phone"
          pattern="[0-9]{10}"
          placeholder="10 digit mobile number" required>

        <button class="btn" type="submit">
          Register Student →
        </button>
      </form>
    </div>
  HTML
end

# ALL STUDENTS PAGE - PAGE 3
def students_page
  records = students

  rows = records.map do |s|
    <<~HTML
      <tr>
        <td>#{esc(s['id'])}</td>
        <td>#{esc(s['name'])}</td>
        <td>#{esc(s['roll'])}</td>
        <td>#{esc(s['email'])}</td>
        <td>#{esc(s['department'])}</td>
        <td>#{esc(s['year'])}</td>
        <td>
          <form action="/delete" method="post">
            <input type="hidden" name="id" value="#{esc(s['id'])}">
            <button class="delete" type="submit"
              onclick="return confirm('Delete this student?')">
              Delete
            </button>
          </form>
        </td>
      </tr>
    HTML
  end.join

  <<~HTML
    <div class="table-box">
      <h1>👨‍🎓 All Student Records</h1>
      <p>Total Registered Students: <b>#{records.length}</b></p>
      <br>

      <table>
        <tr>
          <th>ID</th>
          <th>Name</th>
          <th>Roll Number</th>
          <th>Email</th>
          <th>Department</th>
          <th>Year</th>
          <th>Action</th>
        </tr>
        #{rows.empty? ? '<tr><td colspan="7">No student records found.</td></tr>' : rows}
      </table>

      <br>
      <a class="btn" href="/add">+ Add New Student</a>
    </div>
  HTML
end

# SEARCH STUDENT PAGE - PAGE 4
def search_page(query = '', results = nil)
  result_html = ''

  if results
    result_html = if results.empty?
      '<div class="message">No matching student found.</div>'
    else
      results.map do |s|
        <<~HTML
          <div class="card">
            <h3>👨‍🎓 #{esc(s['name'])}</h3>
            <p><b>Roll Number:</b> #{esc(s['roll'])}</p>
            <p><b>Email:</b> #{esc(s['email'])}</p>
            <p><b>Department:</b> #{esc(s['department'])}</p>
            <p><b>Academic Year:</b> #{esc(s['year'])}</p>
            <p><b>Phone:</b> #{esc(s['phone'])}</p>
          </div>
        HTML
      end.join
    end
  end

  <<~HTML
    <div class="form-box">
      <h1>🔍 Search Student</h1>
      <form action="/search" method="get">
        <label>Enter Name or Roll Number</label>
        <input type="text" name="q"
          value="#{esc(query)}"
          placeholder="Search student..." required>
        <button class="btn" type="submit">Search Now</button>
      </form>
    </div>

    <div class="section">
      <h2>Search Results</h2>
      <div class="cards">#{result_html}</div>
    </div>
  HTML
end

# ABOUT PAGE - PAGE 5
def about_page
  <<~HTML
    <section class="hero">
      <h1>About Our Portal 💡</h1>
      <p>
        A simple student information management
        application developed using Ruby programming.
      </p>
    </section>

    <section class="section">
      <h2>Our Project</h2>
      <div class="cards">
        <div class="card">
          <div class="emoji">🎯</div>
          <h3>Our Objective</h3>
          <p>To make student information management simple and efficient.</p>
        </div>

        <div class="card">
          <div class="emoji">💻</div>
          <h3>Technology</h3>
          <p>Ruby, WEBrick, HTML, CSS and CSV storage.</p>
        </div>

        <div class="card">
          <div class="emoji">🚀</div>
          <h3>Our Vision</h3>
          <p>Provide an easy digital platform for student records.</p>
        </div>
      </div>
    </section>
  HTML
end

# CONTACT PAGE - PAGE 6
def contact_page
  <<~HTML
    <section class="hero">
      <h1>Contact Us 📞</h1>
      <p>Welcome! Get in touch with our student portal team.</p>
    </section>

    <section class="section">
      <h2>Contact Information</h2>

      <div class="cards">
        <div class="card">
          <div class="emoji">📧</div>
          <h3>Email</h3>
          <p>support@studentportal.com</p>
        </div>

        <div class="card">
          <div class="emoji">📱</div>
          <h3>Phone</h3>
          <p>+91 9876543210</p>
        </div>

        <div class="card">
          <div class="emoji">🏫</div>
          <h3>College</h3>
          <p>Student Management Department</p>
        </div>
      </div>
    </section>
  HTML
end

# START WEB SERVER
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

  case [path, method]

  when ['/', 'GET']
    res.body = layout('Home', home_page)

  when ['/add', 'GET']
    res.body = layout('Add Student', add_page)

  when ['/add', 'POST']
    data = CGI.parse(req.body || '')

    name = data['name'].to_a.first.to_s.strip
    roll = data['roll'].to_a.first.to_s.strip
    email = data['email'].to_a.first.to_s.strip
    department = data['department'].to_a.first.to_s.strip
    year = data['year'].to_a.first.to_s.strip
    phone = data['phone'].to_a.first.to_s.strip

    if [name, roll, email, department, year, phone].any?(&:empty?)
      res.status = 400
      res.body = layout('Error',
        '<div class="message">Please fill all fields.</div><center><a class="btn" href="/add">Try Again</a></center>')
    elsif students.any? { |s| s['roll'].to_s.casecmp?(roll) }
      res.status = 400
      res.body = layout('Error',
        '<div class="message">This roll number already exists.</div><center><a class="btn" href="/add">Try Again</a></center>')
    else
      id = students.length + 1

      save_student([
        id, name, roll, email, department, year, phone
      ])

      res.body = layout('Success',
        "<div class='message'>🎉 Student registered successfully!</div><center><a class='btn' href='/students'>View Students</a><a class='btn' href='/add'>Add Another</a></center>")
    end

  when ['/students', 'GET']
    res.body = layout('All Students', students_page)

  when ['/search', 'GET']
    query = CGI.parse(req.query_string.to_s)['q'].to_a.first.to_s.strip

    results = if query.empty?
      []
    else
      students.select do |s|
        s['name'].to_s.downcase.include?(query.downcase) ||
        s['roll'].to_s.downcase.include?(query.downcase)
      end
    end

    res.body = layout('Search Student', search_page(query, results))

  when ['/delete', 'POST']
    data = CGI.parse(req.body || '')
    id = data['id'].to_a.first.to_s

    records = students.reject { |s| s['id'].to_s == id }

    CSV.open(FILE, 'w') do |csv|
      csv << %w[id name roll email department year phone]
      records.each do |s|
        csv << %w[id name roll email department year phone].map { |key| s[key] }
      end
    end

    res.body = layout('Delete Student',
      "<div class='message'>Student record deleted successfully.</div><center><a class='btn' href='/students'>View Students</a></center>")

  when ['/about', 'GET']
    res.body = layout('About', about_page)

  when ['/contact', 'GET']
    res.body = layout('Contact', contact_page)

  else
    res.status = 404
    res.body = layout('Not Found',
      '<div class="form-box"><h1>404 - Page Not Found</h1><a class="btn" href="/">Back Home</a></div>')
  end
end

trap('INT') { server.shutdown }

puts "Student Portal Started!"
puts "Open browser: http://localhost:3000"

server.start
