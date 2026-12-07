# Heroku: the web dyno runs Puma (with Solid Queue inside it when SOLID_QUEUE_IN_PUMA=true),
# and every deploy runs the new migrations before the new code goes live.
web: bundle exec puma -C config/puma.rb
release: bin/rails db:migrate
