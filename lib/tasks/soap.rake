# frozen_string_literal: true

namespace :soap do
  desc "Test the GijonSoap service"
  task login: :environment do
    client = GijonSoap.login
    puts client.token
  rescue StandardError => e
    puts "GijonSoap test failed: #{e.message}"
    puts e.backtrace
  end

  task :dni, [:dni] => :environment do |_t, args|
    dni = args[:dni]
    if dni.nil?
      puts "You must provide a dni"
      exit 1
    end
    client = GijonSoap.dni(dni)
    puts client.data_response
  rescue StandardError => e
    puts "GijonSoap test failed: #{e.message}"
    puts e.backtrace
  end
end
