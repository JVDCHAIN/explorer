defmodule Explorer.ExchangeRates.Source.CoinVindax do
  @moduledoc """
  Adapter for fetching exchange rates from https://api.vindax.com/api/
  """

  alias Explorer.ExchangeRates.{Source, Token}
  alias Explorer.Chain

  import Source, only: [to_decimal: 1]
  require Logger
  @behaviour Source

  @impl Source
  def format_data(%{"priceUSD" => _} = json_data) do
    # lastPrice = json_data["priceUSD"]
    # lastPrice = json_data["lastPrice"]
    [
      %Token{
        available_supply: to_decimal(0),
        total_supply: to_decimal(0),
        btc_value: to_decimal(0),
        id: nil,
        last_updated: json_data["closeTime"],
        market_cap_usd: to_decimal(0),
        name: json_data["name"],
        symbol: Explorer.coin(),
        usd_value: to_decimal(1.29),
        volume_24h_usd: to_decimal(json_data["volume"])
      }
    ]
  end

  @impl Source
  def format_data(_) do
    # Logger.debug(fn -> "------------------ Get default price VD ------------------- " end)
    [
      %Token{
        available_supply: to_decimal(0),
        total_supply: to_decimal(0),
        btc_value: to_decimal(0),
        id: nil,
        last_updated: DateTime.utc_now(),
        market_cap_usd: to_decimal(0),
        name: Explorer.coin(),
        symbol: Explorer.coin(),
        usd_value: to_decimal(1.29),
        volume_24h_usd: to_decimal(0)
      }
    ]
  end

  @impl Source
  def source_url do
    coin = Explorer.coin()
    symbol = if coin, do: String.upcase(Explorer.coin()), else: nil
    if symbol, do: "#{api_quotes_latest_url()}?symbol=VD", else: nil
  end

  @impl Source
  def source_url(input) do
    case Chain.Hash.Address.cast(input) do
      {:ok, _} ->
        # todo: find symbol by contract address hash
        nil

      _ ->
        symbol = if input, do: input |> String.upcase(), else: nil

        id =
          case symbol do
            {:ok, id} ->
              id

            _ ->
              nil
          end

        if id, do: "#{api_quotes_latest_url()}?symbol=VD", else: nil
    end
  end

  # @impl Source
  # def headers do
  #   []
  # end

  defp base_url do
    config(:base_url) || "https://api.vindax.com/api/v1"
  end

  defp api_quotes_latest_url do
    "#{base_url()}/currency/quote"
  end

  @spec config(atom()) :: term
  defp config(key) do
    Application.get_env(:explorer, __MODULE__, [])[key]
  end
end
