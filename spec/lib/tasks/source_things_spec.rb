require 'rails_helper'
require 'stringio'

Rails.application.load_tasks unless defined?(CocktailPage)

RSpec.describe 'Cocktail source parsing' do
  it 'finds recipe links and excludes ingredient links and duplicate image links' do
    page = IndexPage.new
    html = <<~HTML
      <a href="/martini-cocktail-recipe">Martini</a>
      <a href="/ingredients/gin-cocktail-recipe">Gin</a>
      <a href="/martini-cocktail-recipe"><img src="martini.jpg"></a>
      <a href="/about">About</a>
    HTML
    allow(page).to receive(:fetch).and_yield(StringIO.new(html))

    expect(page.cocktails).to eq([{ name: 'Martini', detail_url: '/martini-cocktail-recipe' }])
  end

  it 'parses amounts, fractional quantities, ingredient names, and unknown units' do
    page = CocktailPage.new('Martini', '/martini-cocktail-recipe')
    html = <<~HTML
      <meta charset="utf-8">
      <div class="recipe__recipe"><ul>
        <li><span class="amount">2<span>oz</span></span> <span class="ingredient"><a>Gin</a></span></li>
        <li><span class="amount">½<span>oz</span></span> <span class="ingredient">Vermouth</span></li>
        <li><span class="amount">1<span>lb</span></span> <span class="ingredient">Ice</span></li>
        <li><span class="ingredient">Optional garnish</span></li>
      </ul></div>
    HTML
    allow(page).to receive(:fetch).and_yield(StringIO.new(html))

    expect(page.as_json).to eq({
      name: 'Martini',
      source_url: '/martini-cocktail-recipe',
      ingredients: [
        { name: 'Gin', amount: 2.0, unit: 'oz', amount_string: '2oz Gin' },
        { name: 'Vermouth', amount: 0.5, unit: 'oz', amount_string: '½oz Vermouth' },
        { name: 'Ice', amount: 1.0, unit: 'unknown', amount_string: '1lb Ice' }
      ]
    })
  end
end
