defmodule Wesender do
  @moduledoc """
  Officiële Elixir SDK voor de WeSender e-mail API.

  ## Gebruik

      iex> ws = Wesender.new(System.fetch_env!("WS_API_KEY"))
      iex> Wesender.send_email(ws, %{
      ...>   from:    "noreply@joudomein.nl",
      ...>   to:      "klant@voorbeeld.nl",
      ...>   subject: "Welkom!",
      ...>   html:    "<p>Bedankt.</p>"
      ...> })
      {:ok, %{"id" => "em_01hw...", "status" => "queued"}}
  """

  @base_url "https://api.wesender.nl"

  defstruct [:api_key, :base_url]

  @type t :: %__MODULE__{api_key: String.t(), base_url: String.t()}

  @doc "Maak een nieuwe client aan."
  @spec new(String.t(), keyword()) :: t()
  def new(api_key, opts \\ []) do
    %__MODULE__{
      api_key:  api_key,
      base_url: Keyword.get(opts, :base_url, @base_url),
    }
  end

  # ── E-mails ────────────────────────────────────────────────────────────────

  @doc "Verstuur een e-mail."
  @spec send_email(t(), map()) :: {:ok, map()} | {:error, term()}
  def send_email(%__MODULE__{} = ws, params) do
    post(ws, "/emails", params)
  end

  @doc "Verstuur meerdere e-mails in één aanroep."
  @spec send_batch(t(), [map()]) :: {:ok, [map()]} | {:error, term()}
  def send_batch(%__MODULE__{} = ws, emails) do
    case post(ws, "/emails/batch", %{emails: emails}) do
      {:ok, %{"data" => data}} -> {:ok, data}
      other                    -> other
    end
  end

  @doc "Haal één e-mail op via ID."
  @spec get_email(t(), String.t()) :: {:ok, map()} | {:error, term()}
  def get_email(%__MODULE__{} = ws, id), do: get(ws, "/emails/#{id}")

  @doc "Haal een lijst van e-mails op."
  @spec list_emails(t(), keyword()) :: {:ok, [map()]} | {:error, term()}
  def list_emails(%__MODULE__{} = ws, opts \\ []) do
    limit = Keyword.get(opts, :limit, 50)
    case get(ws, "/emails?limit=#{limit}") do
      {:ok, %{"data" => data}} -> {:ok, data}
      other                    -> other
    end
  end

  # ── Domeinen ───────────────────────────────────────────────────────────────

  @doc "Haal alle domeinen op."
  @spec list_domains(t()) :: {:ok, [map()]} | {:error, term()}
  def list_domains(%__MODULE__{} = ws) do
    case get(ws, "/domains") do
      {:ok, %{"data" => data}} -> {:ok, data}
      other                    -> other
    end
  end

  @doc "Voeg een domein toe."
  @spec create_domain(t(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_domain(%__MODULE__{} = ws, domain) do
    post(ws, "/domains", %{domain: domain})
  end

  @doc "Verifieer DNS-records van een domein."
  @spec verify_domain(t(), String.t()) :: {:ok, map()} | {:error, term()}
  def verify_domain(%__MODULE__{} = ws, id) do
    post(ws, "/domains/#{id}/verify", %{})
  end

  @doc "Verwijder een domein."
  @spec delete_domain(t(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_domain(%__MODULE__{} = ws, id), do: delete(ws, "/domains/#{id}")

  # ── API-sleutels ───────────────────────────────────────────────────────────

  @doc "Haal alle API-sleutels op."
  @spec list_api_keys(t()) :: {:ok, [map()]} | {:error, term()}
  def list_api_keys(%__MODULE__{} = ws) do
    case get(ws, "/api-keys") do
      {:ok, %{"data" => data}} -> {:ok, data}
      other                    -> other
    end
  end

  @doc "Maak een nieuwe API-sleutel aan."
  @spec create_api_key(t(), String.t()) :: {:ok, map()} | {:error, term()}
  def create_api_key(%__MODULE__{} = ws, name) do
    post(ws, "/api-keys", %{name: name})
  end

  @doc "Verwijder een API-sleutel."
  @spec delete_api_key(t(), String.t()) :: {:ok, map()} | {:error, term()}
  def delete_api_key(%__MODULE__{} = ws, id), do: delete(ws, "/api-keys/#{id}")

  # ── Intern ─────────────────────────────────────────────────────────────────

  defp headers(%__MODULE__{api_key: key}) do
    [
      {"Authorization", "Bearer #{key}"},
      {"Content-Type",  "application/json"},
      {"User-Agent",    "wesender-elixir/1.0.0"},
    ]
  end

  defp get(%__MODULE__{base_url: base} = ws, path) do
    case Req.get(base <> path, headers: headers(ws)) do
      {:ok, %{status: s, body: body}} when s in 200..299 -> {:ok, body}
      {:ok, %{status: s, body: body}} -> {:error, {s, body["error"] || "Onbekende fout"}}
      {:error, reason}                -> {:error, reason}
    end
  end

  defp post(%__MODULE__{base_url: base} = ws, path, body) do
    case Req.post(base <> path, headers: headers(ws), json: body) do
      {:ok, %{status: s, body: b}} when s in 200..299 -> {:ok, b}
      {:ok, %{status: s, body: b}} -> {:error, {s, b["error"] || "Onbekende fout"}}
      {:error, reason}             -> {:error, reason}
    end
  end

  defp delete(%__MODULE__{base_url: base} = ws, path) do
    case Req.delete(base <> path, headers: headers(ws)) do
      {:ok, %{status: s, body: b}} when s in 200..299 -> {:ok, b}
      {:ok, %{status: s, body: b}} -> {:error, {s, b["error"] || "Onbekende fout"}}
      {:error, reason}             -> {:error, reason}
    end
  end
end
