
require 'webrick'
require 'cgi'
require 'csv'
require 'fileutils'

PORT = ENV.fetch('PORT', '3000').to_i
DATA_FILE = File.join(__dir__, 'students.csv')

HEADERS = %w[id name roll email department year phone]

unless File.exist?(DATA_FILE)
  CSV.open(DATA_FILE, 'w') { |csv| csv << HEADERS }
end

def esc(value)
  CGI.escapeHTML(value.to_s)
end

def get_students
  CSV.read(DATA_FILE, headers: true).map(&:to_h)
end

def save_students(records)
  CSV.open(DATA_FILE, 'w') do |csv|
    csv << HEADERS
    records.each do |student|
      csv << HEADERS.map { |key| student[key] }
    end
  end
end

def layout(title, content)
  <<~HTML
  <!DOCTYPE html>
  <html lang="en">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>#{esc(title)} | Student Management Portal</title>

    <style>
      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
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
        color: #7041c6;
        font-size: 22px;
        font-weight: bold;
      }

      nav a {
        color: #57358d;
        text-decoration: none;
        font-weight: bold;
        margin: 7px;
      }

      nav a:hover {
        color: #ec4899;
      }

      .hero {
        color: white;
        text-align: center;
        padding: 75px 15px;
      }

      .hero h1 {
        font-size: clamp(32px,6vw,52px);
        margin-bottom: 20px;
      }

      .hero p {
        font-size: 18px;
        line-height: 1.8;
      }

      .btn {
        display: inline-block;
        padding: 13px 23px;
        margin: 10px 5px;
        background: linear-gradient(90deg,#ff599e,#7041c6);
        color: white;
        border: none;
        border-radius: 25px;
        text-decoration: none;
        font-weight: bold;
        cursor: pointer;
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
        grid-template-columns: repeat(auto-fit,minmax(200px,1fr));
        gap: 22px;
        margin-top: 25px;
      }

      .card {
        background: white;
        padding: 28px 18px;
        border-radius: 18px;
        box-shadow: 0 8px 25px #0002;
        transition: .3s;
      }

      .card:hover {
        transform: translateY(-6px);
      }

      .emoji {
        font-size: 42px;
      }

      .card h3 {
        color: #7041c6;
        margin: 13px 0;
      }

      .card p {
        color: #666;
        line-height: 1.7;
        overflow-wrap: anywhere;
      }

      .number {
        color: #7041c6;
        font-size: 36px;
        font-weight: bold;
        margin-top: 12px;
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
        border: none;
        padding: 9px 13px;
        border-radius: 8px;
        cursor: pointer;
      }

      .message {
        width: 90%;
        max-width: 650px;
        margin: 30px auto;
        padding: 18px;
        text-align: center;
        border-radius: 12px;
        background: #dcfce7;
        color: #166534;
      }

      footer {
        padding: 28px;
        color: white;
        text-align: center;
        line-height: 1.8;
      }

      @media(max-width:600px) {
        nav {
          justify-content: center;
          text-align: center;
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
        <a href="/add">Registration</a>
        <a href="/students">Records</a>
        <a href="/search">Search</a>
        <a href="/about">About</a>
      </div>
    </nav>

    #{content}

    <footer>
      <h3>🎓 Student Management Portal</h3>
      <p>Developed using Ruby Programming</p>
      <p>© 2026 All Rights Reserved</p>
    </footer>

  </body>
  </html>
  HTML
end

# PAGE 1: HOME DASHBOARD

def home_page
  records = get_students
  total = records.length
  departments = records.map { |s| s['department'] }.uniq.length

  <<~HTML
    <section class="hero">
      <h1>Welcome to Student Portal 🎓</h1>
      <p>
        Smart Student Management System.
        Manage student information, registration
        and academic records easily.
      </p>

      <a class="btn" href="/add">+ Add Student</a>
      <a class="btn" href="/students">View Records</a>
    </section>

    <section class="section">
      <h2>📊 Dashboard Overview</h2>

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
          <p>Register new students.</p>
        </div>

        <div class="card">
          <div class="emoji">🔍</div>
          <h3>Search</h3>
          <p>Find student details quickly.</p>
        </div>
      </div>
    </section>

    <section class="section">
      <h2>✨ Our Special Features</h2>

      <div class="cards">
        <div class="card">
          <div class="emoji">📋</div>
          <h3>Student Records</h3>
          <p>View and manage student details.</p>
        </div>

        <div class="card">
          <div class="emoji">🔐</div>
          <h3>Easy Management</h3>
          <p>Simple and friendly interface.</p>
        </div>

        <div class="card">
          <div class="emoji">📱</div>
          <h3>Responsive Website</h3>
          <p>Works on phones and computers.</p>
        </div>
      </div>
    </section>
  HTML
end

# PAGE 2: STUDENT REGISTRATION

def add_page
  <<~HTML
    <div class="form-box">
      <h1>📝 Student Registration</h1>

      <form action="/add" method="post">

        <label>Full Name</label>
        <input name="name" type="text"
          placeholder="Enter student name" required>

        <label>Roll Number</label>
        <input name="roll" type="text"
          placeholder="Enter roll number" required>

        <label>Email Address</label>
        <input name="email" type="email"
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
        <input name="phone" type="tel"
          pattern="[0-9]{10}"
          placeholder="Enter 10 digit number" required>

        <button class="btn" type="submit">
          Register Student →
        </button>

      </form>
    </div>
  HTML
end

# PAGE 3: ALL STUDENT RECORDS

def students_page
  records = get_students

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
            <input type="hidden" name="id"
              value="#{esc(s['id'])}">
            <button class="delete" type="submit"
              onclick="return confirm('Delete student?')">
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

      <p>Total Students: <b>#{records.length}</b></p>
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

        #{rows.empty? ? '<tr><td colspan="7">No records available.</td></tr>' : rows}
      </table>

      <br>
      <a class="btn" href="/add">+ Add New Student</a>
    </div>
  HTML
end

# PAGE 4: SEARCH STUDENT

def search_page(query, results)
  result_html = if query.empty?
    '<p>Enter a name or roll number to search.</p>'
  elsif results.empty?
    '<div class="message">No matching student found.</div>'
  else
    results.map do |s|
      <<~HTML
        <div class="card">
          <div class="emoji">👨‍🎓</div>
          <h3>#{esc(s['name'])}</h3>
          <p><b>Roll Number:</b> #{esc(s['roll'])}</p>
          <p><b>Email:</b> #{esc(s['email'])}</p>
          <p><b>Department:</b> #{esc(s['department'])}</p>
          <p><b>Academic Year:</b> #{esc(s['year'])}</p>
          <p><b>Mobile:</b> #{esc(s['phone'])}</p>
        </div>
      HTML
    end.join
  end

  <<~HTML
    <div class="form-box">
      <h1>🔍 Search Student</h1>

      <form action="/search" method="get">
        <label>Name or Roll Number</label>
        <input type="text" name="q"
          value="#{esc(query)}"
          placeholder="Enter student name or roll number"
          required>

        <button class="btn" type="submit">
          Search Now →
        </button>
      </form>
    </div>

    <section class="section">
      <h2>Search Results</h2>
      <div class="cards">
        #{result_html}
      </div>
    </section>
  HTML
end

# PAGE 5: ABOUT AND CONTACT

def about_page
  <<~HTML
    <section class="hero">
      <h1>About Our Project 💡</h1>
      <p>
        Student Management Portal is a web application
        designed to manage student information
        in a simple and organized way.
      </p>
    </section>

    <section class="section">
      <h2>Our Project Details</h2>

      <div class="cards">
        <div class="card">
          <div class="emoji">🎯</div>
          <h3>Objective</h3>
          <p>To simplify student registration and record management.</p>
        </div>

        <div class="card">
          <div class="emoji">💻</div>
          <h3>Technology</h3>
          <p>Ruby, WEBrick, HTML, CSS and CSV storage.</p>
        </div>

        <div class="card">
          <div class="emoji">🚀</div>
          <h3>Vision</h3>
          <p>Provide a simple digital student management platform.</p>
        </div>
      </div>
    </section>

    <section class="section">
      <h2>📞 Contact Us</h2>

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
          <h3>Department</h3>
          <p>Student Management Department</p>
        </div>
      </div>
    </section>
  HTML
end

# WEB SERVER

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
    res.body = layout('Registration', add_page)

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
        '<div class="message">Please complete all fields.</div><center><a class="btn" href="/add">Try Again</a></center>')

    elsif !phone.match?(/\A[0-9]{10}\z/)
      res.status = 400
      res.body = layout('Error',
        '<div class="message">Enter a valid 10-digit mobile number.</div><center><a class="btn" href="/add">Try Again</a></center>')

    elsif get_students.any? { |s| s['roll'].to_s.casecmp?(roll) }
      res.status = 400
      res.body = layout('Error',
        '<div class="message">This roll number is already registered.</div><center><a class="btn" href="/add">Try Again</a></center>')

    else
      id = get_students.map { |s| s['id'].to_i }.max.to_i + 1

      records = get_students
      records << {
        'id' => id.to_s,
        'name' => name,
        'roll' => roll,
        'email' => email,
        'department' => department,
        'year' => year,
        'phone' => phone
      }

      save_students(records)

      res.body = layout('Success',
        '<div class="message">🎉 Student registered successfully!</div><center><a class="btn" href="/students">View Records</a><a class="btn" href="/add">Add Another</a></center>')
    end

  when ['/students', 'GET']
    res.body = layout('Student Records', students_page)

  when ['/search', 'GET']
    query = CGI.parse(req.query_string.to_s)['q'].to_a.first.to_s.strip

    results = get_students.select do |s|
      s['name'].to_s.downcase.include?(query.downcase) ||
      s['roll'].to_s.downcase.include?(query.downcase)
    end

    res.body = layout('Search', search_page(query, results))

  when ['/delete', 'POST']
    data = CGI.parse(req.body || '')
    id = data['id'].to_a.first.to_s

    records = get_students.reject { |s| s['id'].to_s == id }
    save_students(records)

    res.body = layout('Delete',
      '<div class="message">Student record deleted successfully.</div><center><a class="btn" href="/students">View Records</a></center>')

  when ['/about', 'GET']
    res.body = layout('About', about_page)

  else
    res.status = 404
    res.body = layout('Not Found',
      '<div class="form-box"><h1>404 - Page Not Found</h1><a class="btn" href="/">Back Home</a></div>')
  end
end

trap('INT') { server.shutdown }

puts "Student Management Portal Started!"
puts "Port: #{PORT}"

server.start
