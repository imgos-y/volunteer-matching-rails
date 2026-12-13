Rails.application.routes.draw do
  # routes (sistemin address listesi) bir ayar dosyasıdır. her gelen istek bir controller ile eşleşir (yukarıdan aşağıya)
  # draw: bu kurallara göre listeyi oluştur metot.
  resource :session, only: :destroy
  # resource tekil olması sebebi giriş yaparken session id si imzalı bir cookie olarak tutulur bu sebeple adreste numara gerekmez ve tekil yazılır.
  resources :passwords, param: :token, only: [ :new, :create, :edit, :update ]
  # resources toplu standard adress üretir PasswordsController bağlanır. adresteki değişken parçanın adı = param
  resources :events, only: [ :index, :new, :create, :edit, :update ] do
    # EventsContoller'e bağlar only dediği için köşeli parantez içinde yazılanları üretir. get, get, post, get, patch
    member do
      # buradaki adresler tek bir event için patch -> güncelleme isteği cancel metodu çağrılır. cancel standard action değil.
      patch :cancel
      # cancel_event PATCH /events/:id/cancel events#cancel Member kullanma sebebimiz etkinlik id tutabilmesi yoksa rails hangi etkinliği iptal edeceğini bilemezdi.
    end

    resource :event_registration, only: [ :create ]
    resources :event_feedbacks, only: [ :create ]
    resources :messages, only: %i[index create destroy]
    # get-index post-create destroy-delete
    # bir etkinlikte birçok feedback ve messages olur o yüzden çoğul
  end

  resources :notifications, only: [ :index ] do
    # NotificationsController açılır, only dediği için Get isteği ile index metodu kullanılır.get notifications#index
    member { patch :mark_as_read }
    # güncelleme isteği özel action okundu yapar.
  end

  resources :badges, only: [ :index, :new, :create ]
  # get badges#index,get badges#new,post badges#create

  delete "events/:event_id/registration", to: "event_registrations#cancel", as: :cancel_event_registration
  # gönüllü kaydın durumunu cancelled yapıyor -> cancel_event_registration_path
  patch "events/:event_id/registrations/:id/confirm_attendance", to: "event_registrations#confirm_attendance", as: :confirm_attendance
  patch "events/:event_id/registrations/:id/mark_no_show", to: "event_registrations#mark_no_show", as: :mark_no_show

  get "volunteer/my_events", to: "volunteers#my_events", as: :my_events
  # VolunteersController gider my_events, points ve profile metodu çalışır.
  get "volunteer/points", to: "volunteers#points", as: :volunteer_points
  get "volunteer/profile", to: "volunteers#profile", as: :volunteer_profile


  get "organizer/profile", to: "organizers#profile", as: :organizer_profile
  get "organizer/dashboard", to: "organizers#dashboard", as: :organizer_dashboard
  get "organizer/feedbacks", to: "organizers#feedbacks", as: :organizer_feedbacks


  namespace :volunteers do
    # namespace içindeki her şeyin başına volunteers ekler
    resource :session, only: %i[new create]
    resource :registration, only: %i[new create edit update]
  end

  namespace :organizers do
    resource :session, only: %i[ new create ]
    resource :registration, only: %i[ new create edit update ]
  end


  get "up" => "rails/health#show", as: :rails_health_check
  # uygulamanın ayakta olup olmadığını kontrol eder.


  root to: "home#index"
end
