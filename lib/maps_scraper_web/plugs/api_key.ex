defmodule MapsScraperWeb.Plugs.ApiKey do
  @moduledoc """
  Mewajibkan API key pada setiap permintaan `/api`.

  Kunci dikirim lewat header `x-api-key` atau `authorization: Bearer <kunci>`.
  Daftar kunci diambil dari `API_KEYS` (dipisah koma, supaya bisa dirotasi).
  Bila `:required` aktif namun daftar kosong, semua permintaan ditolak.
  """

  import Plug.Conn

  @behaviour Plug

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    keys = config(:keys, [])

    cond do
      keys == [] and not config(:required, false) -> conn
      valid?(presented_key(conn), keys) -> conn
      true -> deny(conn)
    end
  end

  defp presented_key(conn) do
    case get_req_header(conn, "x-api-key") do
      [key | _] when key != "" ->
        key

      _ ->
        case get_req_header(conn, "authorization") do
          ["Bearer " <> key | _] -> String.trim(key)
          ["bearer " <> key | _] -> String.trim(key)
          _ -> nil
        end
    end
  end

  defp valid?(nil, _keys), do: false
  defp valid?("", _keys), do: false

  defp valid?(presented, keys) do
    Enum.reduce(keys, false, fn key, acc -> Plug.Crypto.secure_compare(presented, key) or acc end)
  end

  defp deny(conn) do
    body =
      Jason.encode!(%{
        error: %{code: "unauthorized", message: "API key tidak ada atau tidak valid"}
      })

    conn
    |> put_resp_header("www-authenticate", ~s(Bearer realm="maps_scraper"))
    |> put_resp_content_type("application/json")
    |> send_resp(401, body)
    |> halt()
  end

  defp config(key, default) do
    :maps_scraper
    |> Application.get_env(:api_auth, [])
    |> Keyword.get(key, default)
  end
end
