# wesender (Elixir)

Officiële Elixir SDK voor de [WeSender](https://wesender.nl) e-mail API.

[![Hex.pm](https://img.shields.io/hexpm/v/wesender)](https://hex.pm/packages/wesender)

## Installatie

```elixir
# mix.exs
def deps do
  [{:wesender, "~> 1.0"}]
end
```

## Gebruik

```elixir
ws = Wesender.new(System.fetch_env!("WS_API_KEY"))

# E-mail versturen
{:ok, result} = Wesender.send_email(ws, %{
  from:    "noreply@joudomein.nl",
  to:      "klant@voorbeeld.nl",
  subject: "Welkom!",
  html:    "<p>Bedankt voor je registratie.</p>"
})
IO.puts(result["id"])  # em_01hw...

# Domeinen bekijken
{:ok, domeinen} = Wesender.list_domains(ws)
Enum.each(domeinen, &IO.inspect/1)

# API-sleutel aanmaken
{:ok, sleutel} = Wesender.create_api_key(ws, "Productie")
IO.puts(sleutel["token"])  # ws_live_... (bewaar dit!)
```

## Phoenix-integratie

```elixir
# lib/mijn_app/mailer.ex
defmodule MijnApp.Mailer do
  @ws Wesender.new(System.fetch_env!("WS_API_KEY"))

  def stuur_welkomstmail(naam, email) do
    Wesender.send_email(@ws, %{
      from:    "noreply@joudomein.nl",
      to:      email,
      subject: "Welkom, #{naam}!",
      html:    "<h1>Hoi #{naam}!</h1><p>Bedankt voor je aanmelding.</p>"
    })
  end
end
```

## Vereisten

Elixir 1.14+, Erlang/OTP 25+

## Links

- [Documentatie](https://wesender.nl/docs/sdks/elixir)
- [Issues](https://github.com/wesender/wesender-elixir/issues)
