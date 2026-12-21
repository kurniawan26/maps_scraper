defmodule MapsScraperWeb.Plugs.ApiKeyTest do
  use MapsScraperWeb.ConnCase, async: false

  @key String.duplicate("a", 32)
  @other String.duplicate("b", 32)

  setup do
    previous = Application.get_env(:maps_scraper, :api_auth)
    on_exit(fn -> Application.put_env(:maps_scraper, :api_auth, previous) end)
    :ok
  end

  defp enforce(keys) do
    Application.put_env(:maps_scraper, :api_auth, keys: keys, required: true)
  end

  test "tanpa kunci ditolak 401", %{conn: conn} do
    enforce([@key])
    conn = get(conn, "/api/validations")

    assert json_response(conn, 401)["error"]["code"] == "unauthorized"
    assert get_resp_header(conn, "www-authenticate") != []
  end

  test "kunci salah ditolak", %{conn: conn} do
    enforce([@key])
    conn = conn |> put_req_header("x-api-key", @other) |> get("/api/validations")

    assert json_response(conn, 401)
  end

  test "kunci sah lewat x-api-key diterima", %{conn: conn} do
    enforce([@other, @key])
    conn = conn |> put_req_header("x-api-key", @key) |> get("/api/validations")

    assert json_response(conn, 200)
  end

  test "kunci sah lewat bearer diterima", %{conn: conn} do
    enforce([@key])
    conn = conn |> put_req_header("authorization", "Bearer " <> @key) |> get("/api/validations")

    assert json_response(conn, 200)
  end

  test "wajib tapi daftar kosong menolak semua", %{conn: conn} do
    enforce([])
    conn = conn |> put_req_header("x-api-key", "") |> get("/api/validations")

    assert json_response(conn, 401)
  end

  test "health tetap terbuka", %{conn: conn} do
    enforce([@key])
    Req.Test.stub(MapsScraper.Scraper.Client, &Req.Test.json(&1, %{"status" => "ok"}))
    conn = get(conn, "/api/health")

    assert json_response(conn, 200)["status"] == "ok"
  end
end
