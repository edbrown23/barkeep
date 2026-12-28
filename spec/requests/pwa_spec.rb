require 'rails_helper'

RSpec.describe 'Installable app', type: :request do
  it 'links a manifest whose icons exist at their declared sizes and whose shortcuts resolve' do
    get root_path
    expect(response.body).to include('<link rel="manifest" href="/manifest.json">')

    get '/manifest.json'
    expect(response).to be_successful
    expect(response.media_type).to eq('application/json')
    manifest = response.parsed_body
    expect(manifest).to include('name' => 'Barkeep', 'start_url' => '/', 'display' => 'standalone')
    expect(manifest['icons'].map { |icon| icon['purpose'] }).to include('any', 'maskable')

    manifest['icons'].each do |icon|
      header = Rails.public_path.join(icon['src'].delete_prefix('/')).binread(24)
      expect(header[16, 8].unpack('NN').join('x')).to eq(icon['sizes'])
    end
    manifest['shortcuts'].each do |shortcut|
      expect(Rails.application.routes.recognize_path(shortcut['url'])).to include(:controller)
    end
  end

  it 'serves the service worker as revalidated JavaScript from the root scope' do
    get '/service-worker.js'
    expect(response).to be_successful
    expect(response.media_type).to eq('text/javascript')
    expect(response.headers['Cache-Control']).to include('max-age=0')
  end
end
