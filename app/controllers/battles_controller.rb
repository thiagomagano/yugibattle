require 'json'
require 'http'
require 'uri'

class BattlesController < ApplicationController
  def index
    @carta1 = pega_carta_aleatoria
    @carta2 = pega_carta_aleatoria


    @vencedor = decide_vencedor(@carta1, @carta2)
  end

  private

  ENDPOINT_CARTA_ALEATORIA = 'https://db.ygoprodeck.com/api/v7/randomcard.php'

  def pega_carta_aleatoria
    uri = ENDPOINT_CARTA_ALEATORIA
    res = Net::HTTP.get_response(uri)

    if res.is_a?(Net::HTTPSucess)
      begin
        data = JSON.parse(res.body)
        normaliza_carta(data)
      rescue JSON::ParserError
        placeholder_card("Resposta inválida da API")
      end
    else
      placeholder_card("Erro HTTP: #{res.code}")
    end

    rescue StandardError => e
      placeholder_card("Erro: #{e.message}")
  end

  def normaliza_carta(data)
    {
      'name' => data['name'] || 'Sem nome',
      'atk' => (data['atk'].is_a?(Numeric) ? data['atk'] : data['atk'].to_i rescue 0),
      'def' => data['def'],
      'type' => data['type'],
      'desc' => data['desc'],
      'image_url' => data.dig('card_images', 0, 'image_url') || data.dig('card_images', 0, 'image_url_small'),
      'raw' => data
    }
  end

  def placeholder_card(msg)
    {
      'name' => "Carta indisponível",
      'atk' => 0,
      'def' => 0,
      'type' => "N/A",
      'desc' => msg,
      'image_url' => nil,
      'raw' => {}
    }
  end

  def decide_vencedor(carta1, carta2)
    atk1 = (carta1['atk'] || 0).to_i
    atk2 = (carta2['atk'] || 0).to_i

    if atk1 > atk2
      {result: "#{carta1['name']} venceu!", winner:1, atk1: atk1, atk2: atk2}
    elsif atk2 > atk1
      {result: "#{carta2['name']} venceu!", winner:2, atk1: atk1, atk2: atk2}
    else
      {result: "Empate", winner:0, atk1: atk1, atk2: atk2}
    end
  end
end
