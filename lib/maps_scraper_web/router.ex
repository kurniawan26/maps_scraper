defmodule MapsScraperWeb.Router do
  use MapsScraperWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :authenticated do
    plug MapsScraperWeb.Plugs.ApiKey
  end

  scope "/api", MapsScraperWeb do
    pipe_through :api

    get "/health", PlaceController, :health
  end

  scope "/api", MapsScraperWeb do
    pipe_through [:api, :authenticated]

    get "/places", PlaceController, :index
    post "/places", PlaceController, :index

    get "/instagram", InstagramController, :index
    post "/instagram", InstagramController, :index

    get "/tiktok", TikTokController, :index
    post "/tiktok", TikTokController, :index

    get "/website", WebsiteController, :index
    post "/website", WebsiteController, :index

    get "/marketplace", MarketplaceController, :index
    post "/marketplace", MarketplaceController, :index

    post "/validate", SubjectController, :create

    post "/validations", ValidationController, :create
    get "/validations", ValidationController, :index
    get "/validations/:id", ValidationController, :show
  end
end
