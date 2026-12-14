FROM ruby:3.4-slim

WORKDIR /app

COPY Gemfile ./
RUN bundle install

COPY app.rb ./

EXPOSE 8000

CMD ["bundle", "exec", "ruby", "app.rb"]
