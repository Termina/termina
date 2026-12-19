
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.server/main!) (:mode :js) (:reload-fn 'app.server/reload!) (:target :node)
      :feature-policy $ {}
      :modules $ [] |recollect/ |ws-edn.calcit/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |fuzzy-filter/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
    :page $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |cumulo-reel.calcit/ |fuzzy-filter/ |alerts.calcit/ |respo-feather.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            assert-type
              {} $ :states $ assert-type ({}) respo.schema/StateValue
              Map Tag respo.schema/StateValue
          :examples $ []
          :schema $ quote $ Ref (Map Tag respo.schema/StateValue)
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store None
          :examples $ []
          :schema $ quote $ Ref
            Option $ Map Tag schema/DataValue
        '*store-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store-twig (TwigVal :nil)
          :examples $ []
          :schema $ quote $ Ref TwigVal
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! ()
            let
                opened $ fn (event) (simulate-login!) &unit
                closed $ fn (event)
                  reset! *store-twig $ TwigVal :nil
                  reset! *store None
                  render-app!
                  println "|Lost connection!"
                  , &unit
                receive $ fn (data) (on-server-data data) &unit
              ws-edn.client/ws-connect-typed! (resolve-websocket-url)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper $ {}
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some receive
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when
              and config/dev? $ match op
                (:states _ _) false
                _ true
              println |Dispatch op
            match op
              (:states cursor s)
                do
                  reset! *states $ update-states @*states cursor s
                  render-app!
              (:effect/connect) (connect!)
              _ $ ws-send! $ app.schema/op-to-wire op
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            if config/dev? $ calcit.js/load-console-formatter!
            println "|Running mode:" $ if config/dev? |dev |release
            render-app!
            connect!
            add-event-listener! |keydown $ fn (event) (on-window-keydown event)
            on-page-touch $ fn () $ if (.none? @*store) (connect!) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            .unwrap $ respo-browser/query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (raw-data)
            let
                data $ decode-map-as (schema/edn->data raw-data) (Map Tag app.schema/DataValue)
                kind $ match (schema/field-or data :kind :unknown)
                  (Tag k) k
                  _ :unknown
              match kind
                :patch $ let
                    frame $ decode-map-as
                      .unwrap-or (get data :data) |
                      , 'String
                    changes $ schema/decode-changes frame
                    next-twig $ patch-twig-val @*store-twig changes
                  when config/dev? $ println |Changes changes
                  reset! *store-twig next-twig
                  reset! *store $ Some $ decode-map-as (schema/twig-val->data next-twig) (Map Tag app.schema/DataValue)
                  render-app!
                _ $ println "|unknown server data kind:" data
            , &unit
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Unit) (:features :io :state)
        'on-window-keydown $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-window-keydown (event)
            let
                keyboard-event $ js-ffi.browser/keyboard-event-host event
              when
                and
                  = |k $ js-ffi.browser/keyboard-event-key keyboard-event
                  keyboard-event :meta-key?
                match @*store
                  (:some store)
                    clear-current-route! store $ fn (op)
                      ws-send! $ app.schema/op-to-wire op
                      , &unit
                  (:none) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn EventHost (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            let
                show-hud! $ js-cast hud! $ Fn String (JsNullish String) (-> Unit) (:features :js-ffi)
              if
                or (js-present? client-errors) (js-present? server-errors)
                show-hud! |error $ str client-errors &newline server-errors
                do (show-hud! |inactive nil) (clear-cache!) (render-app!) (println "|Code updated.")
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! mount-target
              comp-container
                match (get @*states :states)
                  (:some v)
                    match v
                      (Map s) s
                      _ $ assert-type ({}) respo.schema/States
                  (:none)
                    assert-type ({}) respo.schema/States
                , @*store
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'resolve-websocket-url $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn resolve-websocket-url ()
            app.util/websocket-url (location-href)
              decode-map-as (:port config/site) 'Number
          :examples $ []
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            let
                raw $ storage-get $ assert-type (:storage-key config/site) String
              match raw
                (:some text)
                  do (println "|Found storage.")
                    match (edn:parse text)
                      (:ok parsed)
                        ws-send! $ app.schema/op-to-wire $ app.schema/Op :user/log-in
                          decode-map-as (schema/edn->data parsed) (List String)
                      (:err err) (println "|Invalid login storage:" err)
                    , &unit
                (:none) (println "|Found no storage.")
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            respo.core :refer $ render! clear-cache! realize-ssr!
            respo.cursor :refer $ update-states
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            cumulo-util.core :refer $ on-page-touch
            |bottom-tip :default hud!
            |./calcit.build-errors :default client-errors
            |../js-out/calcit.build-errors :default server-errors
            js-ffi.browser :refer $ EventHost add-event-listener! location-href storage-get
            respo.ffi.browser :as respo-browser
            app.util :refer $ websocket-url clear-current-route!
            recollect.edn-diff :refer $ TwigVal patch-twig-val
    'app.comp.command $ %{} 'FileEntry
      :defs $ {}
        'comp-command-button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-command-button (workflow)
            div
              {}
                :style $ {}
                  :background-color $ hsl 100 120 60
                  :padding "|0 8px"
                  :display :inline-block
                  :cursor :pointer
                  :margin 4
                  :color $ hsl 0 0 40
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                  &doseq
                    command $ .to-list $ .distinct-values
                      match (get workflow :commands)
                        (:some value)
                          decode-map-as value $ Map String $ Map Tag app.schema/DataValue
                        (:none) ({})
                    d! $ app.schema/Op :effect/run $ assert-type
                      {}
                        :command $ decode-map-as
                          .unwrap $ get command :code
                          , 'String
                        :cwd $ join-path
                          decode-map-as
                            .unwrap $ get workflow :base-dir
                            , 'String
                          decode-map-as
                            .unwrap $ get command :path
                            , 'String
                        :title $ app.schema/field-or command :title None
                      Map Tag app.schema/DataValue
                  , &unit
              <> $ decode-map-as
                .unwrap $ get workflow :name
                , 'String
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> respo.schema/Component) (:generics V)
        'comp-command-editor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-command-editor (states base-command on-submit)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ decode-map-as
                  let
                      fallback $ if (.some? base-command)
                        select-keys (.unwrap base-command) ([] :code :path :title)
                        {} (:title |) (:code |) (:path |./)
                    match (get states :data)
                      (:some v) (app.schema/value-or v fallback)
                      (:none) fallback
                  Map Tag String
              div
                {} $ :style $ merge ui/column
                  {} $ :padding "|0 16px 16px"
                div ({})
                  <> |Command $ {} (:font-size 16) (:font-family ui/font-fancy)
                space-y 8
                input $ {}
                  :style $ merge ui/input $ {} (:width 320) (:font-family ui/font-code)
                  :value $ .unwrap $ get state :title
                  :placeholder |title...
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :states cursor $ assoc state :title (app.util/event-value e)
                    , &unit
                space-y 8
                input $ {}
                  :style $ merge ui/input $ {} (:width 320) (:font-family ui/font-code)
                  :value $ .unwrap $ get state :code
                  :placeholder "|Command code"
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :states cursor $ assoc state :code (app.util/event-value e)
                    , &unit
                space-y 8
                input $ {}
                  :style $ merge ui/input $ {} (:width 320) (:font-family ui/font-code)
                  :value $ .unwrap $ get state :path
                  :placeholder "|Command path"
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :states cursor $ assoc state :path (app.util/event-value e)
                    , &unit
                space-y 16
                div
                  {} $ :style ui/row-parted
                  span $ {}
                  button
                    {} (:style style/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        on-submit state d!
                        d! $ app.schema/Op :states cursor None
                        , &unit
                    <> |Submit
          :examples $ []
          :schema $ quote $ Fn respo.schema/States
            Option $ Map Tag app.schema/DataValue
            Fn (Map Tag String)
              Fn app.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'comp-command-row $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-command-row (states command workflow-id)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ decode-map-as
                  app.schema/field-or states :data $ {} $ :pop? false
                  Map Tag Bool
                remove-plugin $ use-confirm (>> states :remove) ({})
              div
                {} $ :style style-command-row
                div
                  {} $ :style ui/row-parted
                  div
                    {} $ :style ui/row-middle
                    <>
                      decode-map-as
                        app.schema/value-or (app.schema/field-or command :title None) |Task
                        , 'String
                      {} $ :font-size 20
                    space-x 8
                    comp-icon :play
                      {} (:font-size 14) (:cursor :pointer)
                        :color $ hsl 200 80 70
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.schema/Op :effect/run $ assert-type
                          {}
                            :cwd $ decode-map-as
                              .unwrap $ get command :path
                              , 'String
                            :command $ decode-map-as
                              .unwrap $ get command :code
                              , 'String
                            :title $ app.schema/field-or command :title None
                          Map Tag app.schema/DataValue
                        , &unit
                  div
                    {} $ :style ui/row-parted
                    comp-icon :edit-2
                      &{} :font-size 14 :color (hsl 200 80 60) :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.schema/Op :states cursor $ assoc state :pop? true
                        , &unit
                    comp-modal
                      {} (:title |Demo)
                        :style $ {} $ :width 400
                        :container-style $ {}
                        :render $ fn (on-close)
                          fn-type $ Fn
                            Fn
                              Fn app.schema/Op $ -> Unit
                              -> Unit
                            -> respo.schema/Component
                          comp-command-editor (>> states :edit-command) (Some command)
                            fn (command-draft d!)
                              fn-type $ Fn (Map Tag String)
                                Fn app.schema/Op $ -> Unit
                                -> Unit
                              d! $ app.schema/Op :workflow/edit-command $ assert-type
                                [] workflow-id
                                  decode-map-as
                                    .unwrap $ get command :id
                                    , 'String
                                  , command-draft
                                Tuple String String $ Map Tag String
                              on-close d!
                              , &unit
                      .unwrap $ get state :pop?
                      fn (d!)
                        fn-type $ Fn
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :pop? false
                        , &unit
                    space-x 8
                    comp-icon :x
                      &{} :font-size 18 :color (hsl 0 80 60) :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .show remove-plugin d! $ fn ()
                          fn-type $ Fn $ -> Unit
                          d! $ app.schema/Op :workflow/remove-command $ [] workflow-id
                            decode-map-as
                              .unwrap $ get command :id
                              , 'String
                          , &unit
                        , &unit
                div
                  {} $ :style $ merge ui/row-middle
                    {} $ :font-family ui/font-code
                  <>
                    decode-map-as
                      .unwrap $ get command :path
                      , 'String
                    {} (:display :inline-block)
                      :background-color $ hsl 0 0 100 $ Some 0.2
                      :padding "|0 8px"
                  space-x 24
                  <>
                    decode-map-as
                      .unwrap $ get command :code
                      , 'String
                    {}
                      :background-color $ hsl 0 0 100 $ Some 0.2
                      :padding "|0 8px"
                      :display :inline-block
                      :min-width 320
                .render remove-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Map Tag app.schema/DataValue) String (-> respo.schema/Component) (:features :io :state)
        'style-command-row $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-command-row
            merge ui/column $ {}
              :border $ str "|1px solid " $ hsl 0 0 100 (Some 0.3)
              :border-radius |4px
              :padding "|8px 8px"
              :width 600
              :min-width :max-content
              :margin "|16px 8px"
              :color :white
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.command
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> <> span div input button a
            respo.comp.space :refer $ space-x space-y
            feather.core :refer $ comp-i comp-icon
            respo-alerts.core :refer $ use-confirm comp-modal
            app.style :as style
            app.util :refer $ join-path
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'StoreView $ %{} 'CodeEntry (:doc "|页面只读投影；不替代网络原 Map，不丢弃 patch 中未展示的扩展字段。")
          :code $ quote $ defstruct StoreView (:logged-in? Bool)
            :session $ Map Tag app.schema/DataValue
            :reel-length Number
            :router $ Option $ Map Tag app.schema/DataValue
            :user $ Option $ Map Tag app.schema/DataValue
            :count $ Option Number
            :color $ Option String
          :examples $ []
          :schema $ quote StructDef
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states raw-store)
            let
                store? $ match
                  try-decode-map-as raw-store $ Option $ Map Tag app.schema/DataValue
                  (:ok opt) opt
                  (:err _)
                    if (app.schema/absent? raw-store) None $ Some $ decode-map-as (app.schema/normalize-data raw-store) (Map Tag app.schema/DataValue)
              match store?
                (:none)
                  div ({}) (comp-offline)
                (:some store)
                  let
                      view $ decode-view store
                    div
                      {} $ :class-name $ str-spaced css/global css/fullscreen css/column css-container
                      comp-navigation (:logged-in? view)
                        match (:router view)
                          (:none) None
                          (:some router)
                            Some $ decode-map-as
                              .unwrap $ get router :name
                              , Tag
                        :count view
                      if (:logged-in? view)
                        let
                            router $ .unwrap $ :router view
                            router-data $ .unwrap $ get router :data
                          match
                            decode-map-as
                              .unwrap $ get router :name
                              , 'Tag
                            :profile $ div ({})
                              comp-profile
                                .unwrap $ :user view
                                decode-map-as router-data $ Map String String
                            :home $ div ({})
                              comp-home (>> states :home)
                                decode-map-as router-data $ Map Tag app.schema/DataValue
                            :workflows $ div ({})
                              comp-workflow-container (>> states :workflows)
                                decode-map-as
                                  .unwrap $ get
                                    decode-map-as router-data $ Map Tag app.schema/DataValue
                                    , :workflows
                                  Map String $ Map Tag app.schema/DataValue
                            :history $ div ({})
                              comp-history $ decode-map-as
                                .unwrap $ get
                                  decode-map-as router-data $ Map Tag app.schema/DataValue
                                  , :histories
                                List $ Map Tag app.schema/DataValue
                            :process $ let
                                process $ decode-map-as
                                  .unwrap $ get
                                    decode-map-as router-data $ Map Tag app.schema/DataValue
                                    , :detail
                                  Map Tag app.schema/DataValue
                              if (empty? process)
                                div ({}) (<> "|Process unavailable")
                                div ({})
                                  comp-process-detail (>> states :detail) process
                            _ $ div ({}) (comp-missing router)
                        div ({})
                          comp-login $ >> states :login
                      comp-status-color $ :color view
                      if dev?
                        Some $ comp-inspect |Store store $ {} (:bottom 0) (:left 0) (:max-width |100%)
                        , None
                      comp-messages
                        decode-map-as
                          .unwrap-or
                            get (:session view) :messages
                            {}
                          Map String app.schema/DataValue
                        {}
                        fn (info d!)
                          fn-type $ Fn (Map Tag respo-message.schema/MessageField)
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :session/remove-message $ decode-map-as (app.schema/normalize-data info) (Map Tag app.schema/DataValue)
                          , &unit
                      if dev?
                        Some $ comp-reel (:reel-length view) ({})
                        , None
          :examples $ []
          :schema $ quote $ Fn respo.schema/States Store (-> respo.schema/Component) (:generics Store) (:features :io :state)
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline ()
            div
              {} $ :style $ merge ui/global ui/fullscreen ui/column-dispersive
                {} $ :background-color $ :theme config/site
              div $ {} $ :style
                {} $ :height 0
              div $ {} $ :style
                {}
                  :background-image $ str "|url(" (:icon config/site) "|)"
                  :width 128
                  :height 128
                  :background-size :contain
              div
                {}
                  :style $ {} (:cursor :pointer) (:line-height |32px)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :effect/connect
                    , &unit
                <> "|No connection..." $ {} (:font-family ui/font-fancy) (:font-size 24)
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'comp-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status-color (color)
            div $ {} (:class-name css-status)
              :style $ match color
                (:none) ({})
                (:some value)
                  {} $ :background-color value
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> respo.schema/Component)
        'css-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-container
            {} $ |& $ {}
              :color $ hsl 0 0 70
          :examples $ []
          :schema $ quote String
        'css-status $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-status
            {} $ |& $ {} (:width 24) (:height 24) (:position :absolute) (:bottom 60) (:left 8) (:border-radius |50%) (:opacity 0.6) (:pointer-events :none)
          :examples $ []
          :schema $ quote String
        'decode-view $ %{} 'CodeEntry (:doc "|在页面入口检查原 Map 投影，只选择实际读取的字段；未展示字段仍留在客户端原始 Store。")
          :code $ quote $ defn decode-view (raw)
            decode-map-as
              .filter-kv
                decode-map-as (app.schema/normalize-data raw) (Map Tag app.schema/DataValue)
                fn (key value)
                  and
                    .includes? (#{} :logged-in? :session :reel-length :router :user :count :color) key
                    not $ and (app.schema/absent? value)
                      .includes? (#{} :router :user :count :color) key
              , StoreView
          :examples $ []
          :schema $ quote $ Fn Input (-> StoreView) (:generics Input) (:open :decode)
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.css :as css
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> div span button
            respo.comp.inspect :refer $ comp-inspect
            respo.comp.space :refer $ space-x space-y
            app.comp.navigation :refer $ comp-navigation
            app.comp.profile :refer $ comp-profile
            app.comp.login :refer $ comp-login
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            app.schema :as schema
            app.config :as config
            app.comp.missing :refer $ comp-missing
            app.comp.home :refer $ comp-home
            app.comp.workflow :refer $ comp-workflow-container
            app.comp.history :refer $ comp-history
            app.comp.process-detail :refer $ comp-process-detail
            respo.css :refer $ defstyle
    'app.comp.history $ %{} 'FileEntry
      :defs $ {}
        'comp-history $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-history (histories)
            div
              {} $ :class-name css-history-page
              div ({})
                button $ {} (:class-name css/button) (:inner-text |Clear)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :process/clear-history
                    , &unit
              space-y 16
              if (empty? histories)
                <> |Empty $ {} (:font-family ui/font-fancy) (:font-weight 100) (:color :white)
                list->
                  {} $ :style $ merge ui/flex
                    {} (:overflow :auto) (:padding "|16px 0 120px 0")
                  -> histories $ map $ fn (history)
                    []
                      decode-map-as (app.schema/field-or history :id |) 'String
                      div
                        {} $ :class-name $ str-spaced css/row-middle css-history
                        <>
                          format-date-time $ decode-map-as
                            .unwrap-or (get history :started-at) 0
                            , 'Number
                          decode-map-as css-date-text 'String
                        <>
                          decode-map-as
                            app.schema/value-or (app.schema/field-or history :title None) |Task
                            , 'String
                          decode-map-as
                            merge style/text $ {} $ :min-width 160
                            , respo.schema/TextStyle
                        <>
                          decode-map-as
                            .unwrap $ get history :command
                            , 'String
                          decode-map-as
                            merge style/text $ {} $ :min-width 160
                            , respo.schema/TextStyle
                        <>
                          decode-map-as
                            .unwrap $ get history :cwd
                            , 'String
                          decode-map-as (merge style/text) respo.schema/TextStyle
          :examples $ []
          :schema $ quote $ Fn
            List $ Map Tag app.schema/DataValue
            -> respo.schema/Component
        'css-date-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-date-text
            {} $ |& $ merge style/text
              assert-type
                {} (:font-size 12)
                  :color $ hsl 0 0 70
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'css-history $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-history
            {}
              |& $ {} (:margin |0px)
                :background-color $ hsl 200 40 28
                :padding "|4px 8px"
                :width 960
                :min-width :max-content
                :border-bottom $ str "|1px solid " $ hsl 0 0 0 (Some 0.2)
                :word-break :break-word
              |&:hover $ {} $ :background-color (hsl 200 40 32)
          :examples $ []
          :schema $ quote String
        'css-history-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-history-page
            {} $ |& $ merge ui/flex ui/column
              assert-type
                {} (:padding "|16px 16px") (:font-family ui/font-code) (:overflow :auto)
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'format-date-time $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-date-time (timestamp) (raise "|Date formatting requires JavaScript")
          :examples $ []
          :ffi $ {} (:target :browser)
            :js $ {}
              :inline "|(timestamp) => { const value = dayjsPackage.default(timestamp).format(\"MM-DD HH:mm:ss\"); if (typeof value !== \"string\") { throw new TypeError(\"dayjs.format returned non-string\"); } return value; }"
              :modules $ {} $ :dayjsPackage |dayjs
          :schema $ quote $ Fn Number (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.history
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> list-> span div button
            respo.comp.space :refer $ space-x space-y
            app.style :as style
            respo.css :refer $ defstyle
            respo-ui.css :as css
    'app.comp.home $ %{} 'FileEntry
      :defs $ {}
        'comp-empty $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-empty ()
            span $ {}
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'comp-home $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-home (states router-data)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ let
                    fallback $ {} (:query |) (:pop? false)
                    raw-state $ match (get states :data)
                      (:some v) (app.schema/value-or v fallback)
                      (:none) fallback
                  decode-map-as
                    match (try-struct->map raw-state)
                      (:some m) m
                      (:none) raw-state
                    , app.schema/HomeState
                workflows $ decode-map-as
                  .unwrap-or (get router-data :workflows) ({})
                  Map String $ Map Tag app.schema/DataValue
                processes $ decode-map-as
                  .unwrap-or (get router-data :processes) ({})
                  Map Number $ Map Tag app.schema/DataValue
                raw-enlarge-view $ app.schema/field-or router-data :enlarge-view None
                enlarge-view $ app.schema/optional-process-id raw-enlarge-view
              div
                {} $ :class-name $ str-spaced css/expand css/column css-home
                space-y 8
                div
                  {} $ :class-name $ str-spaced css/expand css/row
                  match enlarge-view
                    (:none) (comp-empty)
                    (:some process-id)
                      match (get processes process-id)
                        (:none) (comp-empty)
                        (:some large-process)
                          comp-process-detail (>> states :enlarge) large-process
                  div
                    {} $ :class-name $ str-spaced css/expand css/column
                    div
                      {} (:class-name css/row-parted)
                        :style $ {} (:align-items :center) (:padding "|0 8px")
                      div
                        {} $ :class-name $ str-spaced css/flex css/row-middle
                        input $ {} (:class-name css-filter) (:placeholder |filter...)
                          :value $ :query state
                          :on-input $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            d! $ app.schema/Op :states cursor $ assoc state :query (app.util/event-value e)
                            , &unit
                        list->
                          {}
                            :class-name $ str-spaced css/flex css/row
                            :style $ {} $ :flex-wrap :wrap
                          map
                            sort
                              filter
                                .to-list $ .keys workflows
                                fn (workflow-id)
                                  decode-map-as
                                    .unwrap $ get
                                      parse-by-letter
                                        lower-case $ decode-map-as
                                          .unwrap $ get
                                            .unwrap $ get workflows workflow-id
                                            , :name
                                          , 'String
                                        lower-case $ :query state
                                      , :matches?
                                    , 'Bool
                              fn (left-id right-id)
                                .compare
                                  decode-map-as
                                    .unwrap $ get
                                      .unwrap $ get workflows left-id
                                      , :name
                                    , 'String
                                  decode-map-as
                                    .unwrap $ get
                                      .unwrap $ get workflows right-id
                                      , :name
                                    , 'String
                            fn (workflow-id)
                              [] workflow-id $ comp-command-button $ .unwrap (get workflows workflow-id)
                      div
                        {} $ :class-name css/row-middle
                        button $ {}
                          :class-name $ str-spaced css/button style/css-button
                          :inner-text |Run
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            d! $ app.schema/Op :states cursor $ assoc state :pop? true
                            , &unit
                        comp-modal
                          {} (:title |Demo)
                            :style $ {} $ :width 400
                            :container-style $ {}
                            :render $ fn (on-close)
                              fn-type $ Fn
                                Fn
                                  Fn *dispatch-op $ -> Unit
                                  -> Unit
                                -> respo.schema/Component
                              comp-command-editor (>> states :quick-run) None $ fn (draft d!)
                                fn-type $ Fn (Map Tag String)
                                  Fn *dispatch-op $ -> Unit
                                  -> Unit
                                d! $ app.schema/Op :effect/run $ assert-type
                                  {}
                                    :command $ .unwrap $ get draft :code
                                    :cwd $ .unwrap $ get draft :path
                                    :title $ .unwrap $ get draft :title
                                  Map Tag app.schema/DataValue
                                on-close d!
                                , &unit
                          :pop? state
                          fn (d!)
                            fn-type $ Fn
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            d! $ app.schema/Op :states cursor $ assoc state :pop? false
                            , &unit
                        space-x 8
                        button $ {}
                          :class-name $ str-spaced css/button style/css-button
                          :inner-text "|Kill all"
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            &doseq
                              pid $ .to-list $ .keys
                                decode-map-as
                                  .unwrap-or (get router-data :processes) ({})
                                  Map Number $ Map Tag app.schema/DataValue
                              d! $ app.schema/Op :effect/kill pid
                            , &unit
                        space-x 8
                        a
                          {} (:class-name css/link)
                            :on-click $ fn (e d!)
                              fn-type $ Fn respo.schema/RespoEvent
                                Fn *dispatch-op $ -> Unit
                                -> Unit
                              d! $ app.schema/Op :process/clear
                              , &unit
                          <> |Clear
                    list->
                      {} $ :class-name $ str-spaced css/flex css-process-list
                      map
                        sort
                          filter
                            .to-list $ .keys processes
                            fn (pid)
                              not= (Some pid) enlarge-view
                          fn (left-id right-id)
                            let
                                left-process $ .unwrap $ get processes left-id
                                right-process $ .unwrap $ get processes right-id
                                left-alive? $ decode-map-as
                                  .unwrap $ get left-process :alive?
                                  , 'Bool
                                right-alive? $ decode-map-as
                                  .unwrap $ get right-process :alive?
                                  , 'Bool
                              if (= left-alive? right-alive?)
                                if left-alive?
                                  -
                                    decode-map-as
                                      .unwrap $ get left-process :started-at
                                      , 'Number
                                    decode-map-as
                                      .unwrap $ get right-process :started-at
                                      , 'Number
                                  -
                                    decode-map-as
                                      .unwrap $ get right-process :started-at
                                      , 'Number
                                    decode-map-as
                                      .unwrap $ get left-process :started-at
                                      , 'Number
                                if left-alive? -1 1
                        fn (pid)
                          [] pid $ comp-process $ .unwrap (get processes pid)
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Map Tag app.schema/DataValue) (-> respo.schema/Component) (:features :io :state) (:open :decode)
        'css-filter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-filter
            {} $ |& $ {} (:min-width 60) (:width 60) (:background-color :transparent)
              :color $ hsl 0 0 100 $ Some 0.8
              :border-width "|0 0 1px 0"
              :border-bottom $ str "|1px solid " $ hsl 0 0 100 (Some 0.5)
              :border-radius 0
              :outline :none
              :line-height |28px
              :font-size 14
              :font-family ui/font-normal
              :padding "|0 8px"
          :examples $ []
          :schema $ quote String
        'css-home $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-home
            {} $ |& $ merge ui/flex ui/column
              assert-type
                {} (:padding "|8px 0px") (:overflow :auto)
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'css-process-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-process-list
            {} $ |& $ {} (:overflow :auto) (:flex-wrap :wrap) (:padding-bottom 120) (:align-items :flex-start) (:gap |8px) (:grid-template-columns "|repeat(auto-fit, minmax(560px, 1fr))") (:grid-auto-flow :dense) (:display :grid) (:padding-bottom 120) (:margin "|0 8px") (:overflow :auto)
          :examples $ []
          :schema $ quote String
        'lower-case $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn lower-case (text)
            decode-map-as
              calcit.js/to-calcit-data (.!toLowerCase text) true
              , 'String
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.home
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp >> list-> button <> span div a input
            app.comp.process :refer $ comp-process
            app.comp.process-detail :refer $ comp-process-detail
            app.util :refer $ join-path
            app.style :as style
            app.comp.command :refer $ comp-command-button comp-command-editor
            fuzzy-filter.core :refer $ parse-by-letter
            respo-alerts.core :refer $ comp-modal
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.css :as css
            respo.css :refer $ defstyle
    'app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'comp-login $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-login (states)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ decode-map-as
                  match (get states :data)
                    (:some value) (app.schema/value-or value initial-state)
                    (:none) initial-state
                  Map Tag String
              div
                {} $ :style $ merge ui/flex ui/center
                div ({})
                  div
                    {} $ :style $ {}
                    div ({})
                      input $ {} (:placeholder |Username)
                        :value $ .unwrap $ get state :username
                        :style ui/input
                        :on-input $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :states cursor $ assoc state :username (app.util/event-value e)
                          , &unit
                    space-y 8
                    div ({})
                      input $ {} (:placeholder |Password)
                        :value $ .unwrap $ get state :password
                        :style ui/input
                        :on-input $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :states cursor $ assoc state :password (app.util/event-value e)
                          , &unit
                  space-y 8
                  div
                    {} $ :style $ {} (:text-align :right)
                    span $ {} (:inner-text "|Sign up")
                      :style $ merge style/link
                      :on-click $ on-submit
                        .unwrap $ get state :username
                        .unwrap $ get state :password
                        , true
                    space-x 8
                    span $ {} (:inner-text "|Log in")
                      :style $ merge style/link
                      :on-click $ on-submit
                        .unwrap $ get state :username
                        .unwrap $ get state :password
                        , false
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component)
        'initial-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-state
            {} (:username |) (:password |)
          :examples $ []
          :schema $ quote $ Map Tag String
        'on-submit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-submit (username password signup?)
            fn (e dispatch!)
              fn-type $ Fn respo.schema/RespoEvent
                Fn schema/Op $ -> Unit
                -> Unit
              dispatch! $ if signup?
                app.schema/Op :user/sign-up $ [] username password
                app.schema/Op :user/log-in $ [] username password
              storage-set! (:storage-key config/site)
                format-cirru-edn $ [] username password
              , &unit
          :examples $ []
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn schema/Op $ -> Unit
              -> Unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.login
          :require
            respo.core :refer $ defcomp <> div input button span
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            app.schema :as schema
            app.style :as style
            app.config :as config
            js-ffi.browser :refer $ storage-set!
    'app.comp.missing $ %{} 'FileEntry
      :defs $ {} $ 'comp-missing
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-missing (router)
            div ({}) (<> "|Page missing")
              div
                {} $ :style $ {} (:font-family ui/font-code)
                <> $ str router
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (-> respo.schema/Component) (:generics V)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.missing
          :require
            hsl.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> span div
    'app.comp.navigation $ %{} 'FileEntry
      :defs $ {}
        'comp-navigation $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navigation (logged-in? router count-members)
            div
              {} $ :class-name css-nav
              div
                {} $ :style ui/row
                render-entry router :home |Termina
                space-x 16
                render-entry router :workflows |Workflows
                space-x 16
                render-entry router :history |History
              div
                {}
                  :style $ {} $ :cursor |pointer
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :router/change $ {} (:name :profile)
                    , &unit
                <> $ if logged-in? |Me |Guest
                space-x 8
                <> $ match count-members
                  (:none) |
                  (:some n) (to-string n)
          :examples $ []
          :schema $ quote $ Fn Bool (Option Tag) (Option Number) (-> respo.schema/Component)
        'css-nav $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-nav
            {} $ |& $ merge ui/row-center
              assert-type
                {} (:height 32) (:justify-content :space-between) (:padding "|0 16px") (:font-size 16)
                  :border-bottom $ str "|1px solid " $ hsl 0 0 0 (Some 0.1)
                  :font-family ui/font-fancy
                  :background-color $ hsl 0 0 0 $ Some 0.04
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'render-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-entry (router router-name title)
            div
              {}
                :style $ merge style-logo $ if
                  match router
                    (:none) false
                    (:some active-route) (= router-name active-route)
                  {} $ :color :white
                  {}
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn *dispatch-op $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :router/change $ {} (:name router-name)
                  , &unit
              <> title
          :examples $ []
          :schema $ quote $ Fn (Option Tag) Tag String (-> respo.schema/Element)
        'style-logo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-logo
            decode-map-as
              {} (:cursor :pointer)
                :color $ hsl 0 0 60
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.navigation
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp <> >> span div
            app.config :as config
            respo.css :refer $ defstyle
    'app.comp.process $ %{} 'FileEntry
      :defs $ {}
        'comp-process $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-process (process)
            let
                content $ decode-map-as
                  .unwrap $ get process :content
                  List $ Map Tag app.schema/DataValue
              div
                {} $ :class-name css-process
                div
                  {} (:class-name css-title-bar)
                    :style $ if
                      decode-map-as
                        .unwrap $ get process :alive?
                        , 'Bool
                      {} $ :background-color $ hsl 50 100 60
                      {}
                  div
                    {} $ :class-name css/row-middle
                    <>
                      decode-map-as
                        app.schema/value-or (app.schema/field-or process :title None) |Task
                        , 'String
                      decode-map-as
                        merge style/text $ {} $ :color :black
                        , respo.schema/TextStyle
                  div
                    {} $ :class-name css/row-middle
                    button $ {} (:class-name css/button)
                      :style $ {}
                        :background $ hsl 0 0 0 $ Some 0.1
                        :color :white
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :session/enlarge $ decode-map-as
                          .unwrap $ get process :pid
                          , 'Number
                        , &unit
                      :inner-text |Enlarge
                    ; space-x 8
                    ; a $ {} (:class-name css/link)
                      :on-click $ fn (e d!)
                        d! $ app.schema/Op :router/change $ {} (:name :process)
                          :params $ {} $ :id (app.schema/field-or process :pid None)
                      :inner-text |View
                    if
                      decode-map-as
                        .unwrap $ get process :alive?
                        , 'Bool
                      a
                        {} (:class-name css-link-kill)
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            d! $ app.schema/Op :effect/kill $ decode-map-as
                              .unwrap $ get process :pid
                              , 'Number
                            , &unit
                        <> |Kill
                      a $ {} (:style style/link) (:inner-text |Redo)
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :effect/run $ assert-type
                            {}
                              :cwd $ decode-map-as
                                .unwrap $ get process :cwd
                                , 'String
                              :command $ decode-map-as
                                .unwrap $ get process :command
                                , 'String
                              :title $ app.schema/field-or process :title None
                            Map Tag app.schema/DataValue
                          d! $ app.schema/Op :process/remove-dead $ decode-map-as
                            .unwrap $ get process :pid
                            , 'Number
                          , &unit
                div
                  {} $ :class-name $ str-spaced css/expand css-process-log
                  <>
                    decode-map-as
                      .unwrap $ get process :command
                      , 'String
                    decode-map-as (merge style/text) respo.schema/TextStyle
                  space-x 8
                  <>
                    decode-map-as
                      .unwrap $ get process :cwd
                      , 'String
                    decode-map-as
                      merge style/text $ {} $ :color (hsl 0 0 60)
                      , respo.schema/TextStyle
                if (empty? content) None $ Some $ list->
                  {} $ :class-name css-content-list
                  -> content (take-last 4)
                    map-indexed $ fn (idx chunk)
                      [] idx $ let
                          urls $ find-urls $ decode-map-as
                            .unwrap $ get chunk :data
                            , 'String
                        div
                          {} $ :style $ {} (:margin-top 2) (:display :block)
                            :background-color $ hsl 0 0 0 $ Some 0.5
                          if (empty? urls) None $ Some $ list-> ({})
                            -> urls $ map $ fn (url)
                              [] url $ a $ {} (:inner-text url) (:target |_blank) (:href url)
                                :style $ {}
                                  :color $ hsl 200 80 70
                                  :margin "|0 8px"
                          <>
                            decode-map-as
                              .unwrap $ get chunk :data
                              , 'String
                            {}
                              :color $ match
                                decode-map-as
                                  .unwrap $ get chunk :type
                                  , 'Tag
                                :stderr $ hsl 60 80 36
                                :error $ hsl 0 80 50
                                _ $ hsl 60 0 72
                              :padding 8
                              :display :block
                              :white-space :pre-line
          :examples $ []
          :schema $ quote $ Fn (Map Tag app.schema/DataValue) (-> respo.schema/Component)
        'css-content-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-content-list
            {} $ |& $ {} (:font-family ui/font-code) (:white-space :pre) (:font-size 12) (:line-height |1.5em) (:max-height 240) (:overflow :auto) (:border-radius |4px)
          :examples $ []
          :schema $ quote String
        'css-link-kill $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-link-kill
            {} $ |& $ merge style/link
              {} (:color :red) (:border-color :red)
          :examples $ []
          :schema $ quote String
        'css-process $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-process
            {} $ |& $ {} (:font-family ui/font-code) (:border-radius |4px) (:display :inline-block) (:vertical-align :top)
          :examples $ []
          :schema $ quote String
        'css-process-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-process-log
            {} $ |& $ merge ui/row-middle
              assert-type
                {}
                  :background-color $ hsl 0 0 0 $ Some 0.5
                  :font-size 10
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'css-title-bar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-title-bar
            {} $ |& $ merge ui/row-parted
              assert-type
                {}
                  :background-color $ hsl 0 0 100 $ Some 0.4
                  :color :black
                  :padding "|4px 4px"
                  :border-radius |4px
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'find-urls $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-urls (text)
            let
                matched $ .!match text $ calcit.js/new js/RegExp |https?://\S+ |g
              if (js-nullish? matched) ([])
                decode-map-as (calcit.js/to-calcit-data matched) (List String)
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String
            -> $ List String
            :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.process
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x space-y
            respo.core :refer $ defcomp list-> >> <> span div button a
            app.style :as style
            respo-alerts.core :refer $ comp-alerts
            respo.css :refer $ defstyle
            respo-ui.css :as css
    'app.comp.process-detail $ %{} 'FileEntry
      :defs $ {}
        'comp-process-detail $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-process-detail (states process)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ let
                    fallback $ {} (:filter |) (:filter? true) (:wrap? true) (:all-log? false) (:hide-thread-info? false)
                    raw-state $ match (get states :data)
                      (:some v)
                        if (app.schema/absent? v) fallback v
                      (:none) fallback
                  decode-map-as
                    match (try-struct->map raw-state)
                      (:some m) m
                      (:none) raw-state
                    , app.schema/DetailState
                content $ decode-map-as
                  .unwrap $ get process :content
                  List $ Map Tag app.schema/DataValue
                command-plugin $ use-prompt (>> states :command)
                  {} (:text "|change command")
                    :initial $ decode-map-as
                      .unwrap $ get process :command
                      , 'String
              div
                {} (:class-name css-process)
                  :style $ {} $ :flex 2
                div
                  {} $ :class-name css/row-parted
                  div
                    {} $ :style $ merge ui/row-middle
                      {} $ :gap 4
                    input $ {} (:type |checkbox)
                      :style $ {} (:cursor :pointer) (:opacity 0.8)
                      :checked $ :filter? state
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :filter?
                          not $ :filter? state
                        , &unit
                    if (:filter? state)
                      input $ {} (:class-name css-filter)
                        :value $ :filter state
                        :on-input $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :states cursor $ assoc state :filter (app.util/event-value e)
                          , &unit
                        :placeholder |filter...
                      <> |Filter...
                    input $ {} (:type |checkbox)
                      :style $ {} (:cursor :pointer) (:opacity 0.8)
                      :checked $ :all-log? state
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :all-log?
                          not $ :all-log? state
                        , &unit
                    <> "|All log?"
                    comp-icon :arrow-down
                      {} (:font-size 14) (:class-name css-down-icon)
                        :color $ hsl 0 0 80
                      , on-scroll-down!
                    if (empty? content) None $ Some $ a
                      {}
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn *dispatch-op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :process/shorten-content $ decode-map-as
                            .unwrap $ get process :pid
                            , 'Number
                          , &unit
                        :style style/link
                      <> |Clear
                    space-x 8
                    input $ {} (:type |checkbox)
                      :style $ {} (:cursor :pointer) (:opacity 0.8)
                      :checked $ :hide-thread-info? state
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :hide-thread-info?
                          not $ :hide-thread-info? state
                        , &unit
                    <> |HideThread?
                    input $ {} (:type |checkbox)
                      :style $ {} (:cursor :pointer) (:opacity 0.8)
                      :checked $ :wrap? state
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :wrap?
                          not $ :wrap? state
                        , &unit
                    <> |Wrap?
                  div
                    {} $ :class-name css-toolbar
                    span $ {}
                      :inner-text $ decode-map-as
                        app.schema/value-or (app.schema/field-or process :title None) |Task
                        , 'String
                      :class-name css/font-fancy
                      :style $ merge style/text
                        {} $ :padding "|0 8px"
                        decode-map-as
                          if
                            decode-map-as
                              .unwrap $ get process :alive?
                              , 'Bool
                            {} (:color :black) (:border-radius |4px)
                              :background-color $ hsl 60 100 60
                            {}
                          Map Tag app.schema/DataValue
                      :title $ str
                        decode-map-as
                          .unwrap $ get process :cwd
                          , 'String
                        , &newline $ decode-map-as
                          .unwrap $ get process :command
                          , 'String
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op $ -> Unit
                          -> Unit
                        .show command-plugin d! $ fn (text)
                          fn-type $ Fn String $ -> Unit
                          d! $ app.schema/Op :process/change-command
                            decode-map-as
                              .unwrap $ get process :pid
                              , 'Number
                            , text
                          , &unit
                        , &unit
                    ; space-x 16
                    ; <> (app.schema/field-or process :command None) style/text
                    ; space-x 16
                    ; <> $ merge style/text $ {} (:font-size 12)
                      :color $ hsl 0 0 70
                    ; space-x 16
                    ; <> (app.schema/field-or process :pid None) style/text
                    space-x 8
                    if
                      decode-map-as
                        .unwrap $ get process :alive?
                        , 'Bool
                      a
                        {} (:class-name css/link)
                          :style $ {} (:color :red) (:border-color :red)
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            d! $ app.schema/Op :effect/kill $ decode-map-as
                              .unwrap $ get process :pid
                              , 'Number
                            , &unit
                          :title $ decode-map-as
                            .unwrap $ get process :command
                            , 'String
                        <> |Kill
                      div ({})
                        a $ {} (:class-name css/link) (:inner-text |Redo)
                          :title $ decode-map-as
                            .unwrap $ get process :command
                            , 'String
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            d! $ app.schema/Op :effect/run $ {}
                              :cwd $ decode-map-as
                                .unwrap $ get process :cwd
                                , 'String
                              :command $ decode-map-as
                                .unwrap $ get process :command
                                , 'String
                              :title $ app.schema/field-or process :title None
                              :enlarge? true
                            d! $ app.schema/Op :process/remove-dead $ decode-map-as
                              .unwrap $ get process :pid
                              , 'Number
                            , &unit
                        space-x 8
                        a $ {} (:class-name css/link) (:inner-text |Drop)
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn *dispatch-op $ -> Unit
                              -> Unit
                            d! $ app.schema/Op :router/change $ {} (:name :home)
                            d! $ app.schema/Op :process/remove-dead $ decode-map-as
                              .unwrap $ get process :pid
                              , 'Number
                            , &unit
                space-y 8
                div
                  {} $ :class-name $ str-spaced |scroll-area css-logs-list
                  if
                    not $ empty? process
                    Some $ list->
                      {} $ :style $ {}
                        :white-space $ if (:wrap? state) |pre-wrap |pre
                      -> content
                        filter $ fn (chunk)
                          if
                            or
                              not $ :filter? state
                              blank? $ :filter state
                            , true $ .includes?
                              decode-map-as
                                .unwrap $ get chunk :data
                                , 'String
                              :filter state
                        take-last $ if (:all-log? state) 2000 60
                        map-indexed $ fn (idx chunk)
                          [] idx $ span $ {} (:class-name css-log)
                            :style $ if
                              = :stderr $ decode-map-as
                                .unwrap $ get chunk :type
                                , 'Tag
                              {} $ :color :red
                              {}
                            :inner-text $ do
                              if (:hide-thread-info? state)
                                hide-thread-info $ decode-map-as
                                  .unwrap $ get chunk :data
                                  , 'String
                                decode-map-as
                                  .unwrap $ get chunk :data
                                  , 'String
                              ; .!replace (app.schema/field-or chunk :data None) &newline $ str &newline &newline
                    , None
                  space-y 200
                .render command-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Map Tag app.schema/DataValue) (-> respo.schema/Component) (:features :io :state) (:open :decode)
        'css-down-icon $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-down-icon
            {}
              |& $ {} (:opacity 0.8) (:cursor :pointer)
              |&:hover $ {} $ :opacity 1
          :examples $ []
          :schema $ quote String
        'css-filter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-filter
            {} $ |& $ merge ui/input
              {}
                :color $ hsl 0 0 100
                :background-color $ hsl 0 0 100 $ Some 0
                :border-color $ hsl 0 0 100 $ Some 0.4
          :examples $ []
          :schema $ quote String
        'css-log $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-log
            {} $ |& $ {} (:font-size 12) (:margin |0) (:font-family ui/font-code) (:line-height |20px)
          :examples $ []
          :schema $ quote String
        'css-logs-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-logs-list
            {} $ |& $ merge ui/flex
              assert-type
                {} (:overflow :auto)
                  :border $ str "|1px solid " $ hsl 0 0 100 (Some 0.3)
                  :padding 8
                  :background-color $ hsl 0 0 0 $ Some 0.5
                  :word-break :break-all
                  :line-height 1.4
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'css-process $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-process
            {} $ |& $ merge ui/flex ui/column
              assert-type
                {} (:overflow :auto) (:color |#aaa)
                Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote String
        'css-toolbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-toolbar
            {} $ |& $ merge ui/row-middle
              {} $ :font-family ui/font-code
          :examples $ []
          :schema $ quote String
        'hide-thread-info $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn hide-thread-info (text)
            decode-map-as
              calcit.js/to-calcit-data
                .!replace text (calcit.js/new js/RegExp |^[\d\s\:\-\.\+]+\s+\[[\w\d\s\:\,]+\]\s?) |
                , true
              , 'String
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'on-scroll-down! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-scroll-down! (e d!)
            match (query-selector |.scroll-area)
              (:none) &unit
              (:some raw-element) (element-scroll-to-bottom! raw-element)
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn app.schema/Op (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.process-detail
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> span div pre list-> code button a input
            respo.comp.space :refer $ space-x space-y
            app.style :as style
            respo.css :refer $ defstyle
            feather.core :refer $ comp-icon
            respo-ui.comp :refer $ comp-tabs
            respo-ui.css :as css
            respo-alerts.core :refer $ use-modal-menu use-prompt
            js-ffi.browser :refer $ query-selector DomElementHost element-scroll-to-bottom!
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {}
        'comp-profile $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user members)
            div
              {} $ :style $ merge ui/flex
                {} $ :padding 16
              div
                {} $ :style $ {} (:font-family ui/font-fancy) (:font-size 32) (:font-weight 100)
                <> $ str "|Hello! " $ decode-map-as
                  .unwrap $ get user :name
                  , 'String
              space-y 16
              div
                {} $ :style ui/row
                <> |Members:
                space-x 8
                list->
                  {} $ :style ui/row
                  map
                    .to-list $ .keys members
                    fn (k)
                      let
                          username $ .unwrap $ get members k
                        [] k $ div
                          {} $ :style $ {} (:padding "|0 8px")
                            :border $ str "|1px solid " $ hsl 0 0 80
                            :border-radius |16px
                            :margin "|0 4px"
                          <> username
              space-y 48
              div ({})
                button
                  {}
                    :style $ merge style/button
                    :on-click $ fn (_e _d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      refresh-page!
                      , &unit
                  <> |Refresh
                space-x 8
                button
                  {}
                    :style $ merge style/button $ {} (:color :red) (:border-color :red)
                    :on-click $ fn (_ dispatch!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op $ -> Unit
                        -> Unit
                      dispatch! $ app.schema/Op :user/log-out
                      storage-remove! $ :storage-key config/site
                      , &unit
                  <> "|Log out"
          :examples $ []
          :schema $ quote $ Fn (Map Tag V) (Map String String) (-> respo.schema/Component) (:generics V) (:features :io)
        'refresh-page! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn refresh-page! ()
            let
                url $ location-snapshot
                now $ unix-time-ms
              location-replace! $ str (:protocol url) |// (:host url) |?time= now
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            respo-ui.core :refer $ hsl
            app.schema :as schema
            respo-ui.core :as ui
            respo.core :refer $ defcomp list-> <> span div button
            respo.comp.space :refer $ space-x space-y
            app.config :as config
            app.style :as style
            js-ffi.browser :refer $ storage-remove! location-snapshot location-replace!
    'app.comp.workflow $ %{} 'FileEntry
      :defs $ {}
        'comp-workflow-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-workflow-container (states workflows)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ let
                    fallback $ {} (:focused-id None) (:base-workflow None) (:pop? false)
                    original-state $ match (get states :data)
                      (:some v) (app.schema/value-or v fallback)
                      (:none) fallback
                  match (try-decode-map-as original-state app.schema/WorkflowListState)
                    (:ok st) st
                    (:err _)
                      let
                          state-map $ dissoc
                            decode-map-as (app.schema/normalize-data original-state) (Map Tag app.schema/DataValue)
                            , :base-workflow
                        decode-map-as
                          if
                            app.schema/absent? $ app.schema/field-or state-map :focused-id None
                            dissoc state-map :focused-id
                            , state-map
                          , app.schema/WorkflowListState
              div
                {} $ :style $ merge ui/flex ui/row
                  {} $ :padding 16
                div
                  {} $ :style $ {} (:width 200)
                  div
                    {} $ :style ui/row-parted
                    <> |Workflows $ {} $ :font-family ui/font-fancy
                    comp-icon :plus
                      {} (:font-size 16)
                        :color $ hsl 200 80 60
                        :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.schema/Op :states cursor $ assoc state :pop? true
                        , &unit
                    comp-modal
                      {} (:title |Demo)
                        :style $ {} $ :width 400
                        :container-style $ {}
                        :render $ fn (on-close)
                          fn-type $ Fn
                            Fn
                              Fn app.schema/Op $ -> Unit
                              -> Unit
                            -> respo.schema/Component
                          comp-workflow-editor (>> states :editor) None on-close
                      :pop? state
                      fn (d!)
                        fn-type $ Fn
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :pop? false
                        , &unit
                  space-y 8
                  list-> ({})
                    map
                      sort
                        .to-list $ .keys workflows
                        fn (left-id right-id)
                          .compare
                            decode-map-as
                              .unwrap $ get
                                .unwrap $ get workflows left-id
                                , :name
                              , 'String
                            decode-map-as
                              .unwrap $ get
                                .unwrap $ get workflows right-id
                                , :name
                              , 'String
                      fn (k)
                        let
                            workflow $ .unwrap $ get workflows k
                          [] k $ div
                            {}
                              :style $ merge style-workflow-entry $ {}
                                :background-color $ if
                                  match (:focused-id state)
                                    (:none) false
                                    (:some focused-id)
                                      =
                                        decode-map-as
                                          .unwrap $ get workflow :id
                                          , 'String
                                        , focused-id
                                  hsl 0 0 100 $ Some 0.2
                                  hsl 0 0 100 $ Some 0
                              :on-click $ fn (e d!)
                                fn-type $ Fn respo.schema/RespoEvent
                                  Fn app.schema/Op $ -> Unit
                                  -> Unit
                                d! $ app.schema/Op :states cursor $ assoc state :focused-id
                                  Some $ decode-map-as
                                    .unwrap $ get workflow :id
                                    , 'String
                                , &unit
                            <> $ decode-map-as
                              .unwrap $ get workflow :name
                              , 'String
                div $ {} $ :style
                  {} (:width 1)
                    :background-color $ hsl 0 0 100 $ Some 0.2
                    :margin 16
                div
                  {} $ :style $ merge ui/flex
                    {} $ :padding 8
                  match (:focused-id state)
                    (:none)
                      div ({})
                        <> |Nothing $ {} (:font-family ui/font-fancy)
                          :color $ hsl 0 0 70
                          :font-size 20
                          :font-weight 100
                    (:some focused-id)
                      match (get workflows focused-id)
                        (:none)
                          div ({})
                            <> |Nothing $ {} (:font-family ui/font-fancy)
                              :color $ hsl 0 0 70
                              :font-size 20
                              :font-weight 100
                        (:some workflow)
                          div ({})
                            comp-workflow-detail (>> states :detail) workflow
          :examples $ []
          :schema $ quote $ Fn respo.schema/States
            Map String $ Map Tag app.schema/DataValue
            -> respo.schema/Component
            :features :io :state
            :open :decode
        'comp-workflow-detail $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-workflow-detail (states workflow)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ decode-map-as
                  app.schema/field-or states :data $ {} (:pop? false) (:edit? false)
                  Map Tag Bool
                remove-plugin $ use-confirm (>> states :remove) ({})
                commands $ decode-map-as
                  .unwrap-or (get workflow :commands) ({})
                  Map String $ Map Tag app.schema/DataValue
              div ({})
                div
                  {} $ :style $ merge ui/row-parted
                  div
                    {} $ :style ui/row-middle
                    <> |Commands $ {} (:font-size 24) (:font-family ui/font-fancy)
                      :color $ hsl 0 0 70
                      :font-weight 100
                    space-x 8
                    <>
                      decode-map-as
                        .unwrap $ get workflow :base-dir
                        , 'String
                      {} (:font-family ui/font-code)
                        :color $ hsl 0 0 70
                    space-x 40
                    comp-icon :plus
                      &{} :font-size 16 :color (hsl 200 80 60) :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.schema/Op :states cursor $ assoc state :pop? true
                        , &unit
                    let
                        on-close $ fn (d!)
                          fn-type $ Fn
                            Fn app.schema/Op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :states cursor $ assoc state :pop? false
                          , &unit
                      comp-modal
                        {} (:title |Demo)
                          :style $ {} $ :width 400
                          :container-style $ {}
                          :render $ fn (on-close)
                            fn-type $ Fn
                              Fn
                                Fn app.schema/Op $ -> Unit
                                -> Unit
                              -> respo.schema/Component
                            comp-command-editor (>> states :add-command) None $ fn (command-draft d!)
                              fn-type $ Fn (Map Tag String)
                                Fn app.schema/Op $ -> Unit
                                -> Unit
                              d! $ app.schema/Op :workflow/add-command $ assert-type
                                {}
                                  :workflow-id $ decode-map-as
                                    .unwrap $ get workflow :id
                                    , 'String
                                  :draft command-draft
                                Map Tag app.schema/DataValue
                              on-close d!
                              , &unit
                        .unwrap $ get state :pop?
                        , on-close
                  div
                    {} $ :style ui/row-parted
                    comp-icon :edit-2
                      &{} :font-size 14 :color (hsl 200 80 60) :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.schema/Op :states cursor $ assoc state :edit? true
                        , &unit
                    comp-modal
                      {} (:title |Demo)
                        :style $ {} $ :width 400
                        :container-style $ {}
                        :render $ fn (on-close)
                          fn-type $ Fn
                            Fn
                              Fn app.schema/Op $ -> Unit
                              -> Unit
                            -> respo.schema/Component
                          comp-workflow-editor (>> states :editor) (Some workflow) on-close
                      .unwrap $ get state :edit?
                      fn (d!)
                        fn-type $ Fn
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ assoc state :edit? false
                        , &unit
                    space-x 8
                    comp-icon :x
                      &{} :font-size 18 :color (hsl 0 80 60) :cursor :pointer
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .show remove-plugin d! $ fn ()
                          fn-type $ Fn $ -> Unit
                          d! $ app.schema/Op :workflow/remove $ decode-map-as
                            .unwrap $ get workflow :id
                            , 'String
                          , &unit
                        , &unit
                list-> ({})
                  map
                    .to-list $ .keys commands
                    fn (k)
                      [] k $ comp-command-row (>> states k)
                        .unwrap $ get commands k
                        decode-map-as
                          .unwrap $ get workflow :id
                          , 'String
                .render remove-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Map Tag app.schema/DataValue) (-> respo.schema/Component) (:features :io :state)
        'comp-workflow-editor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-workflow-editor (states base-workflow on-toggle)
            let
                cursor $ decode-map-as
                  .unwrap $ get states :cursor
                  List app.schema/StateKey
                state $ decode-map-as
                  let
                      fallback $ if (.some? base-workflow)
                        select-keys (.unwrap base-workflow) ([] :name :base-dir)
                        {} (:name |) (:base-dir |./)
                    match (get states :data)
                      (:some v) (app.schema/value-or v fallback)
                      (:none) fallback
                  Map Tag String
              div
                {} $ :style $ merge ui/column
                  {} $ :padding |8px
                div ({})
                  <> |Workflow $ {} $ :font-family ui/font-fancy
                space-y 6
                div ({})
                  input $ {}
                    :style $ merge ui/input $ {} (:width 240)
                    :placeholder "|Workflow name"
                    :value $ .unwrap $ get state :name
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      d! $ app.schema/Op :states cursor $ assoc state :name (app.util/event-value e)
                      , &unit
                space-y 8
                div ({})
                  input $ {}
                    :style $ merge ui/input $ {} (:width 240)
                    :placeholder "|Base directory"
                    :value $ .unwrap $ get state :base-dir
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      d! $ app.schema/Op :states cursor $ assoc state :base-dir (app.util/event-value e)
                      , &unit
                space-y 16
                div
                  {} $ :style ui/row-parted
                  span $ {}
                  button
                    {} (:style style/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        let
                            data $ assert-type
                              select-keys state $ [] :name :base-dir
                              Map Tag app.schema/DataValue
                          if (.some? base-workflow)
                            d! $ app.schema/Op :workflow/edit $ assoc data :id
                              app.schema/field-or (.unwrap base-workflow) :id None
                            d! $ app.schema/Op :workflow/create data
                          d! $ app.schema/Op :states cursor None
                          on-toggle d!
                        , &unit
                    <> |Submit
          :examples $ []
          :schema $ quote $ Fn respo.schema/States
            Option $ Map Tag app.schema/DataValue
            Fn
              Fn app.schema/Op $ -> Unit
              -> Unit
            -> respo.schema/Component
        'style-workflow-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-workflow-entry
            decode-map-as
              {} (:cursor :pointer) (:padding "|0 8px") (:min-width 40) (:min-height 20)
                :border-bottom $ str "|1px solid " $ hsl 0 0 94 (Some 0.1)
                :line-height |36px
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.workflow
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> >> list-> span div input button a
            respo.comp.space :refer $ space-x space-y
            clojure.string :as string
            app.style :as style
            inflow-popup.comp.popup :refer $ comp-popup
            feather.core :refer $ comp-i comp-icon
            app.comp.command :refer $ comp-command-editor comp-command-row
            respo-alerts.core :refer $ use-confirm comp-modal
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Site (:port Number) (:title String) (:icon String) (:dev-ui String) (:release-ui String) (:cdn-url String) (:cdn-folder String) (:upload-folder String) (:server-folder String) (:theme String) (:storage-key String) (:storage-file String)
          :examples $ []
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            let
                mode $ .unwrap-or (get-env |mode) |release
              = mode |dev
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            Site :port 11014 :title |Termina :icon |http://cdn.tiye.me/logo/termina.png :dev-ui |http://localhost:8100/main.css :release-ui |http://cdn.tiye.me/favored-fonts/main.css :cdn-url |http://cdn.tiye.me/termina/ :cdn-folder |tiye.me:cdn/termina :upload-folder |tiye.me:repo/mvc-works/termina/ :server-folder |tiye.me:servers/termina :theme |#eeeeff :storage-key |termina :storage-file |termina.cirru
          :examples $ []
          :schema $ quote Site
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.manager $ %{} 'FileEntry
      :defs $ {}
        '*registry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *registry ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number ProcessHost)
        'EventEmitterHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait EventEmitterHost
            .on $ Fn EventEmitterHost String
              Fn String $ -> Unit
              -> EventEmitterHost
            .set-encoding! $ Fn EventEmitterHost String $ -> EventEmitterHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:on |on) (:set-encoding! |setEncoding)
          :schema $ quote Trait
        'ParsedCommand $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ParsedCommand
            :command String (List String) (Map String String)
          :examples $ []
          :schema $ quote EnumDef
        'ProcessHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait ProcessHost
            :pid $ JsNullish Number
            :stdout 'app.manager/EventEmitterHost
            :stderr 'app.manager/EventEmitterHost
            .on-error! $ Fn ProcessHost String
              Fn JsObject $ -> Unit
              -> ProcessHost
            .on-exit! $ Fn ProcessHost String
              Fn (JsNullish Number) (JsNullish String) (-> Unit)
              -> ProcessHost
            .unref $ Fn ProcessHost $ -> Unit
            .kill $ Fn ProcessHost String $ -> Bool
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
            :names $ {} (:on-error! |on) (:on-exit! |on)
          :schema $ quote Trait
        'create-process! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create-process! (op-data dispatch! sid)
            let
                command $ read-string-field op-data :command
                cwd $ read-string-field op-data :cwd
                jump? $ read-bool-field-or op-data :jump? false
                enlarge? $ read-bool-field-or op-data :enlarge? false
                ; spawn? $ or true $ :spawn? op-data
                proc $ if (includes? command "| | ")
                  js-cast
                    cp/exec command $ js-object $ :cwd cwd
                    , 'app.manager/ProcessHost
                  let
                      parsed $ parse-command command
                    match parsed $
                      :command proc-name args envs
                      let
                          p $ js-cast
                            cp/spawn proc-name (calcit.js/to-js-data args)
                              js-object (:cwd cwd)
                                :env $ calcit.js/to-js-data envs
                                :detached true
                            , 'app.manager/ProcessHost
                        .unref p
                        , p
              match
                js-nullish->option $ .-pid proc
                (:none)
                  do
                    .on-error! proc |error $ fn (event)
                      fn-type $ Fn JsObject $ -> Unit
                      dispatch!
                        app.schema/Op :session/add-message $ str "|Unable to start command: " command "| — " $ :message (normalize-error event)
                        , sid
                      , &unit
                    , &unit
                (:some raw-pid)
                  let
                      pid $ decode-map-as raw-pid 'Number
                    swap! *registry assoc pid proc
                    dispatch!
                      app.schema/Op :process/create $ assert-type
                        {} (:pid pid) (:command command) (:cwd cwd)
                          :title $ app.schema/field-or op-data :title None
                        Map Tag app.schema/DataValue
                      , sid
                    if jump? $ dispatch!
                      app.schema/Op :router/change $ assert-type
                        {} (:name :process)
                          :params $ assert-type
                            {} $ :id pid
                            Map Tag app.schema/DataValue
                        Map Tag app.schema/DataValue
                      , sid
                    if enlarge? $ dispatch! (app.schema/Op :session/enlarge pid) sid
                    .on-exit! proc |exit $ fn (code signal)
                      fn-type $ Fn (JsNullish Number) (JsNullish String) (-> Unit)
                      js/console.warn |[EXIT] code signal
                      dispatch!
                        app.schema/Op :process/error $ app.schema/LogEvent :pid pid :data $ str &newline
                          if (js-nullish? code) (str "|signal: " signal) (str "|exit: " code)
                        , sid
                      dispatch! (app.schema/Op :process/finish pid) sid
                      swap! *registry dissoc pid
                      , &unit
                    .on-error! proc |error $ fn (event)
                      fn-type $ Fn JsObject $ -> Unit
                      dispatch!
                        app.schema/Op :process/error $ app.schema/LogEvent :pid pid :data $ str-spaced |error: (str event)
                        , sid
                      ; dispatch! (app.schema/Op :process/finish pid) sid
                      js/console.error "|[TERMINA] process error" event
                      , &unit
                    .set-encoding! (.-stdout proc) |utf8
                    .on (.-stdout proc) |data $ fn (data)
                      fn-type $ Fn String $ -> Unit
                      dispatch!
                        app.schema/Op :process/stdout $ app.schema/LogEvent :pid pid :data data
                        , sid
                    , &unit
                      .set-encoding! (.-stderr proc) |utf8
                      .on (.-stderr proc) |data $ fn (data)
                        fn-type $ Fn String $ -> Unit
                        dispatch!
                          app.schema/Op :process/stderr $ app.schema/LogEvent :pid pid :data data
                          , sid
                      , &unit &unit
          :examples $ []
          :schema $ quote $ Fn (Map Tag app.schema/DataValue)
            Fn app.schema/Op String (-> Unit) (:features :io :state)
            , String (-> Unit) (:features :io :js-ffi :state)
        'env-chunk? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn env-chunk? (chunk) (raise "|Command classification requires JavaScript")
          :examples $ []
          :ffi $ {} (:target :node)
            :js $ {} $ :inline "|(chunk) => new RegExp(\"^\\\\w+=\").test(chunk)"
          :schema $ quote $ Fn String (-> Bool) (:features :js-ffi)
        'kill-process! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn kill-process! (pid dispatch! sid)
            match (get @*registry pid)
              (:some proc)
                do (eprintln "|[kill] process" proc) (.!kill proc |SIGTERM)
              (:none)
                do (eprintln "|[warn] process not found in registry:" pid @*registry)
                  dispatch! (app.schema/Op :process/finish pid) sid
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn app.schema/Op String (-> Unit) (:features :io :state)
            , String (-> Unit) (:features :io :js-ffi :state)
        'parse-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-command (command)
            let
                tokens $ decode-map-as
                  calcit.js/to-calcit-data $
                    js-cast string-argv $ Fn String (-> JsObject) (:features :js-ffi)
                    , command
                  List String
                env-chunks $ loop
                    remaining tokens
                    found $ assert-type ([]) (List String)
                  fn-type $ Fn (List String) (List String)
                    -> $ List String
                  if (empty? remaining) found $ let
                      chunk $ .unwrap $ first remaining
                    if (env-chunk? chunk)
                      recur (slice remaining 1) (conj found chunk)
                      , found
                command-chunks $ slice tokens $ count env-chunks
                envs $ reduce env-chunks
                  assert-type
                    {}
                      |PATH $ env-or |PATH |
                      |HOME $ env-or |HOME |
                    Map String String
                  fn (acc chunk)
                    fn-type $ Fn (Map String String) String $ -> (Map String String)
                    let
                        parts $ split chunk |=
                        k $ .unwrap $ first parts
                        v $ join-string (slice parts 1) |=
                      assoc acc k v
              ParsedCommand :command
                .unwrap $ nth command-chunks 0
                slice command-chunks 1
                , envs
          :examples $ []
          :schema $ quote $ Fn String (-> ParsedCommand) (:features :js-ffi)
        'read-bool-field-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-bool-field-or (data key fallback)
            match (get data key)
              (:some value) (decode-map-as value 'Bool)
              (:none) fallback
          :examples $ []
          :schema $ quote $ Fn (Map Tag app.schema/DataValue) Tag Bool (-> Bool)
        'read-string-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-string-field (data key)
            match (get data key)
              (:some value) (decode-map-as value 'String)
              (:none)
                raise $ str |Missing-string-field:- key
          :examples $ []
          :schema $ quote $ Fn (Map Tag app.schema/DataValue) Tag (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.manager
          :require (|child_process :as cp) (|string-argv :default string-argv)
            js-ffi.node :refer $ env-or
            js-ffi.shared :refer $ normalize-error
    'app.runtime $ %{} 'FileEntry
      :defs $ {}
        'parse-port $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-port (text)
            match (parse-float text)
              (:ok port)
                if
                  and (integer? port) (>= port 0) (<= port 65535)
                  , port $ raise "|port must be an integer from 0 to 65535"
              (:err _error) (raise "|port must be an integer from 0 to 65535")
          :examples $ []
          :schema $ quote $ Fn String (-> Number)
          :tests $ [] $ %{} 'TestEntry (:name |valid-port-and-node-ephemeral)
            :code $ quote $ do
              assert= 11014 $ parse-port |11014
              assert= 0 $ parse-port |0
        'read-storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-storage-file (filename)
            match (env-get |TERMINA_STORAGE_FILE)
              (:some override)
                if (path-absolute? override) override $ raise "|TERMINA_STORAGE_FILE must be an absolute path"
              (:none)
                match (env-get |HOME)
                  (:some home)
                    path-join (path-join home |.config) filename
                  (:none) (raise "|HOME is required without TERMINA_STORAGE_FILE")
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'report-version! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn report-version! (version-promise version)
            .then! version-promise $ fn (raw-version)
              let
                  npm-version $ decode-map-as (calcit.js/to-calcit-data raw-version true) 'String
                if (= npm-version version) (println |Running-latest-version version)
                  println $ str |New-version- npm-version |-available,-current-one-is- version |.-Please-upgrade!\n\nyarn-global-add-termina\n
            , &unit
          :examples $ []
          :schema $ quote $ Fn PromiseHost String (-> Unit) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.runtime
          :require
            js-ffi.node :refer $ env-get path-join path-absolute?
            js-ffi.shared :refer $ PromiseHost
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'DataValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion DataValue Bool Number String Tag (Option Unit) (List app.schema/DataValue) (Set app.schema/DataValue) (Map app.schema/DataValue app.schema/DataValue)
          :examples $ []
        'Database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Database
            :sessions $ Map String $ Map Tag app.schema/DataValue
            :users $ Map String $ Map Tag app.schema/DataValue
            :workflows $ Map String $ Map Tag app.schema/DataValue
            :processes $ Map Number $ Map Tag app.schema/DataValue
            :histories $ List $ Map Tag app.schema/DataValue
            :extensions $ Map Tag app.schema/DataValue
          :examples $ []
          :schema $ quote StructDef
        'DetailState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct DetailState (:filter String) (:filter? Bool) (:wrap? Bool) (:all-log? Bool) (:hide-thread-info? Bool)
          :examples $ []
          :schema $ quote StructDef
        'HomeState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct HomeState (:query String) (:pop? Bool)
          :examples $ []
          :schema $ quote StructDef
        'LogEvent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LogEvent (:pid Number) (:data String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :doc "|Operations dispatched by page components. Most are forwarded to the server."
          :code $ quote $ defenum Op
            :states (List app.schema/StateKey) app.schema/StatePayload
            :effect/connect
            :effect/persist
            :session/connect
            :session/disconnect
            :user/log-out
            :effect/kill Number
            :effect/run $ Map Tag app.schema/DataValue
            :process/change-command Number String
            :process/clear
            :process/clear-history
            :process/create $ Map Tag app.schema/DataValue
            :process/error app.schema/LogEvent
            :process/finish Number
            :process/remove-dead Number
            :process/shorten-content Number
            :process/stderr app.schema/LogEvent
            :process/stdout app.schema/LogEvent
            :router/change $ Map Tag app.schema/DataValue
            :session/add-message String
            :session/enlarge Number
            :session/enlarge-clear
            :session/remove-message $ Map Tag app.schema/DataValue
            :user/log-in $ List String
            :user/sign-up $ List String
            :workflow/add-command $ Map Tag app.schema/DataValue
            :workflow/create $ Map Tag app.schema/DataValue
            :workflow/edit $ Map Tag app.schema/DataValue
            :workflow/edit-command $ Tuple String String $ Map Tag String
            :workflow/remove String
            :workflow/remove-command $ List String
            :command $ Map Tag app.schema/DataValue
          :examples $ []
          :schema $ quote EnumDef
        'StateKey $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateKey Tag String Number
          :examples $ []
          :schema $ quote UnionDef
        'StatePayload $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StatePayload app.schema/DataValue app.schema/HomeState app.schema/DetailState app.schema/WorkflowListState
          :examples $ []
        'WorkflowListState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct WorkflowListState
            :focused-id $ Option String
            :pop? Bool
          :examples $ []
          :schema $ quote StructDef
        'absent? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn absent? (v)
            if (nil? v) true $ match
              try-decode-map-as v $ Option Unit
              (:ok _) true
              (:err _) false
          :examples $ []
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:open :decode)
        'command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def command
            assert-type
              {} (:id None) (:title |) (:path |.) (:code |)
              Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
        'data->twig-key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn data->twig-key (k)
            match k
              (Tag t)
                TwigKey :tag $ .to-string t
              (String s) (TwigKey :string s)
              (Number n) (TwigKey :number n)
              _ $ raise $ str "|Unsupported map key for TwigKey: " (format-cirru-edn k)
          :examples $ []
          :schema $ quote $ Fn DataValue (-> TwigKey)
        'data->twig-val $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn data->twig-val (v)
            match v
              (Bool b) (TwigVal :bool b)
              (Number n) (TwigVal :number n)
              (String s) (TwigVal :string s)
              (Tag t)
                TwigVal :tag $ .to-string t
              (Option _) (TwigVal :nil)
              (List items)
                TwigVal :list $ map items $ fn (item)
                  fn-type $ Fn DataValue $ -> TwigVal
                  data->twig-val item
              (Set items)
                TwigVal :list $ map (.to-list items)
                  fn (item)
                    fn-type $ Fn DataValue $ -> TwigVal
                    data->twig-val item
              (Map pairs)
                let
                    init $ []
                  TwigVal :map $ foldl (.to-list pairs) init $ fn (acc pair)
                    fn-type $ Fn (List TwigEntry) (Tuple DataValue DataValue)
                      -> $ List TwigEntry
                    append acc $ TwigEntry :key
                      data->twig-key $ nth pair 0
                      , :val $ data->twig-val (nth pair 1)
          :examples $ []
          :schema $ quote $ Fn DataValue (-> TwigVal)
        'database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def database
            Database :sessions ({}) :users ({}) :workflows ({}) :processes ({}) :histories ([]) :extensions $ {}
          :examples $ []
          :schema $ quote Database
        'decode-changes $ %{} 'CodeEntry (:doc "|网络差量的真实检查边界，保留递归 change-op 与有意开放的业务 payload。")
          :code $ quote $ defn decode-changes (raw)
            match (parse-patch-frame raw)
              (:ok changes) changes
              (:err err)
                raise $ str "|Invalid recollect patch frame: " err
          :examples $ []
          :schema $ quote $ Fn String
            -> $ List TwigChange
          :tests $ [] $ %{} 'TestEntry (:name |wire-replace)
            :code $ quote $ let
                expected $ {} $ :text |:VALUE
                next-twig $ data->twig-val expected
                frame $ format-patch-frame $ [] (TwigChange :replace next-twig)
                changes $ decode-changes frame
              assert= expected $ twig-val->data $ patch-twig-val (TwigVal :nil) changes
        'decode-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-database (raw)
            let
                data $ decode-map-as (normalize-data raw) (Map Tag app.schema/DataValue)
              Database :sessions
                decode-map-as
                  .unwrap-or (get data :sessions) ({})
                  Map String $ Map Tag app.schema/DataValue
                , :users
                  decode-map-as
                    .unwrap-or (get data :users) ({})
                    Map String $ Map Tag app.schema/DataValue
                  , :workflows
                    decode-map-as
                      .unwrap-or (get data :workflows) ({})
                      Map String $ Map Tag app.schema/DataValue
                    , :processes
                      filter-map-kv
                        decode-map-as
                          .unwrap-or (get data :processes) ({})
                          Map Number app.schema/DataValue
                        fn (pid record)
                          fn-type $ Fn Number DataValue $ ->
                            MapEntryDecision Number $ Map Tag DataValue
                          MapEntryDecision :keep pid $ tag-fields record
                      , :histories
                        decode-map-as
                          .unwrap-or (get data :histories) ([])
                          List $ Map Tag app.schema/DataValue
                        , :extensions $ -> data (dissoc :sessions) (dissoc :users) (dissoc :workflows) (dissoc :processes) (dissoc :histories)
          :examples $ []
          :schema $ quote $ Fn Input (-> Database) (:generics Input)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-map-roundtrip)
            :code $ quote $ let
                raw $ {}
                  :sessions $ {} $ |s1
                    {} $ :user-id None
                  :users $ {} $ |u1
                    {} (:name |Ada) (:avatar None)
                  :processes $ {} $ 42
                    {} (:pid 42)
                      :content $ []
                  :workflows $ {}
                  :histories $ []
                  :future $ [] |kept None 7
                decoded $ decode-database raw
              assert= (normalize-data raw) (encode-database decoded)
              assert= true $ .some? $ get (:processes decoded) 42
        'decode-log-event $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-log-event (raw)
            let[] (pid text)
              decode-map-as raw $ Tuple Number String
              LogEvent :pid pid :data text
          :examples $ []
          :schema $ quote $ Fn Input (-> LogEvent) (:generics Input)
        'edn->data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->data (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag s) (to-tag s)
              (:symbol s) s
              (:list items)
                map items $ fn (item)
                  fn-type $ Fn EdnValue $ -> DataValue
                  edn->data item
              (:set items)
                let
                    init $ #{}
                  foldl (.to-list items) init $ fn (acc item)
                    fn-type $ Fn (Set DataValue) EdnValue $ -> (Set DataValue)
                    include acc $ edn->data item
              (:map pairs)
                let
                    init $ {}
                  foldl (.to-list pairs) init $ fn (acc pair)
                    fn-type $ Fn (Map DataValue DataValue) (Tuple EdnValue EdnValue)
                      -> $ Map DataValue DataValue
                    assoc acc
                      edn->data $ nth pair 0
                      edn->data $ nth pair 1
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> DataValue)
        'edn->key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn->key (k)
            match k
              (:tag s) (to-tag s)
              (:string s) s
              (:number n) n
              _ $ raise $ str "|Unsupported map key in EdnValue: " (edn:format k)
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> StateKey)
        'encode-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-database (db)
            merge (:extensions db)
              assert-type
                {}
                  :sessions $ :sessions db
                  :users $ :users db
                  :workflows $ :workflows db
                  :processes $ :processes db
                  :histories $ :histories db
                Map Tag DataValue
          :examples $ []
          :schema $ quote $ Fn Database
            -> $ Map Tag DataValue
        'field-or $ %{} 'CodeEntry
          :doc "|Read an optional wire field. A missing or nil field gives the fallback."
          :code $ quote $ defn field-or (fields field fallback)
            match (get fields field)
              (:some value)
                if (absent? value) fallback value
              (:none) fallback
          :examples $ []
          :schema $ quote $ Fn (Map K V) K V (-> V) (:generics K V) (:open :decode)
        'history $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def history
            assert-type
              {} (:id None) (:pid 0) (:started-at 0) (:cwd |) (:command |)
              Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
        'normalize-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn normalize-data (raw)
            match (try-decode-map-as raw app.schema/DataValue)
              (:ok v) v
              (:err _)
                match
                  edn:parse $ format-cirru-edn raw
                  (:ok v) (edn->data v)
                  (:err err)
                    raise $ str "|Failed to normalize data: " err
          :examples $ []
          :schema $ quote $ Fn Input (-> DataValue) (:generics Input)
        'op-to-wire $ %{} 'CodeEntry
          :doc "|Encode anonymous WebSocket operations. The legacy protocol keeps a nil argument for the payload-free clear and logout operations."
          :code $ quote $ defn op-to-wire (op)
            match op
              (:states _ _)
                assert-type ([] :states) (List DataValue)
              (:effect/connect)
                assert-type ([] :effect/connect) (List DataValue)
              (:effect/persist)
                assert-type ([] :effect/persist) (List DataValue)
              (:session/connect)
                assert-type ([] :session/connect) (List DataValue)
              (:session/disconnect)
                assert-type ([] :session/disconnect) (List DataValue)
              (:process/clear)
                assert-type ([] :process/clear None) (List DataValue)
              (:process/clear-history)
                assert-type ([] :process/clear-history None) (List DataValue)
              (:user/log-out)
                assert-type ([] :user/log-out None) (List DataValue)
              (:effect/kill pid)
                assert-type ([] :effect/kill pid) (List DataValue)
              (:effect/run data)
                assert-type ([] :effect/run data) (List DataValue)
              (:process/change-command pid next)
                assert-type ([] :process/change-command pid next) (List DataValue)
              (:process/create data)
                assert-type ([] :process/create data) (List DataValue)
              (:process/error event)
                let
                    pair $ assert-type
                      [] (:pid event) (:data event)
                      List DataValue
                  assert-type ([] :process/error pair) (List DataValue)
              (:process/finish pid)
                assert-type ([] :process/finish pid) (List DataValue)
              (:process/remove-dead pid)
                assert-type ([] :process/remove-dead pid) (List DataValue)
              (:process/shorten-content pid)
                assert-type ([] :process/shorten-content pid) (List DataValue)
              (:process/stderr event)
                let
                    pair $ assert-type
                      [] (:pid event) (:data event)
                      List DataValue
                  assert-type ([] :process/stderr pair) (List DataValue)
              (:process/stdout event)
                let
                    pair $ assert-type
                      [] (:pid event) (:data event)
                      List DataValue
                  assert-type ([] :process/stdout pair) (List DataValue)
              (:router/change data)
                assert-type ([] :router/change data) (List DataValue)
              (:session/add-message msg)
                assert-type ([] :session/add-message msg) (List DataValue)
              (:session/enlarge pid)
                assert-type ([] :session/enlarge pid) (List DataValue)
              (:session/enlarge-clear)
                assert-type ([] :session/enlarge None) (List DataValue)
              (:session/remove-message data)
                assert-type ([] :session/remove-message data) (List DataValue)
              (:user/log-in creds)
                assert-type ([] :user/log-in creds) (List DataValue)
              (:user/sign-up creds)
                assert-type ([] :user/sign-up creds) (List DataValue)
              (:workflow/add-command data)
                assert-type ([] :workflow/add-command data) (List DataValue)
              (:workflow/create data)
                assert-type ([] :workflow/create data) (List DataValue)
              (:workflow/edit data)
                assert-type ([] :workflow/edit data) (List DataValue)
              (:workflow/edit-command item)
                let
                    wid $ nth item 0
                    cid $ nth item 1
                    draft $ nth item 2
                    triple $ assert-type ([] wid cid draft) (List DataValue)
                  assert-type ([] :workflow/edit-command triple) (List DataValue)
              (:workflow/remove wid)
                assert-type ([] :workflow/remove wid) (List DataValue)
              (:workflow/remove-command items)
                assert-type ([] :workflow/remove-command items) (List DataValue)
              (:command data)
                assert-type ([] :command data) (List DataValue)
          :examples $ []
          :schema $ quote $ Fn Op
            -> $ List DataValue
          :tests $ [] $ %{} 'TestEntry (:name |keeps-legacy-process-output-payload)
            :code $ quote $ do
              assert=
                [] :process/stdout $ [] 42 |hello
                op-to-wire $ Op :process/stdout $ LogEvent :pid 42 :data |hello
              assert= ([] :process/clear None)
                op-to-wire $ Op :process/clear
        'optional-process-id $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn optional-process-id (value)
            if (absent? value) None $ if (bool? value)
              if (decode-map-as value 'Bool)
                Some $ decode-map-as value 'Number
                , None
              Some $ decode-map-as value 'Number
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Option Number
            :generics T
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |legacy-empty-and-zero)
            :code $ quote $ do
              assert= None $ optional-process-id None
              assert= None $ optional-process-id false
              assert= (Some 0) (optional-process-id 0)
              assert= (Some 12) (optional-process-id 12)
        'page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def page
            assert-type
              {} (:id None) (:title |) (:time None)
              Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
        'parse-server-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-server-op (raw)
            match raw
              (:list items)
                if (empty? items) None $ match (&list:nth items 0)
                  (:tag op-name)
                    let
                        arg1 $ if
                          > (count items) 1
                          Some $ edn->data $ &list:nth items 1
                          , None
                        arg2 $ if
                          > (count items) 2
                          Some $ edn->data $ &list:nth items 2
                          , None
                      match op-name
                        |effect/persist $ Some $ Op :effect/persist
                        |effect/kill $ match arg1
                          (:some v)
                            Some $ Op :effect/kill $ decode-map-as v 'Number
                          (:none) None
                        |effect/run $ match arg1
                          (:some v)
                            Some $ Op :effect/run $ decode-map-as v (Map Tag app.schema/DataValue)
                          (:none) None
                        |session/connect $ Some $ Op :session/connect
                        |session/disconnect $ Some $ Op :session/disconnect
                        |session/add-message $ match arg1
                          (:some v)
                            Some $ Op :session/add-message $ decode-map-as v 'String
                          (:none) None
                        |session/remove-message $ match arg1
                          (:some v)
                            Some $ Op :session/remove-message $ decode-map-as v (Map Tag app.schema/DataValue)
                          (:none) None
                        |session/enlarge $ match arg1
                          (:some v)
                            if (absent? v)
                              Some $ Op :session/enlarge-clear
                              Some $ Op :session/enlarge $ decode-map-as v 'Number
                          (:none)
                            Some $ Op :session/enlarge-clear
                        |user/log-in $ match arg1
                          (:some v)
                            Some $ Op :user/log-in $ decode-map-as v (List String)
                          (:none) None
                        |user/sign-up $ match arg1
                          (:some v)
                            Some $ Op :user/sign-up $ decode-map-as v (List String)
                          (:none) None
                        |user/log-out $ Some $ Op :user/log-out
                        |router/change $ match arg1
                          (:some v)
                            Some $ Op :router/change $ decode-map-as v (Map Tag app.schema/DataValue)
                          (:none) None
                        |process/create $ match arg1
                          (:some v)
                            Some $ Op :process/create $ decode-map-as v (Map Tag app.schema/DataValue)
                          (:none) None
                        |process/stdout $ match arg1
                          (:some v)
                            Some $ Op :process/stdout $ decode-log-event v
                          (:none) None
                        |process/stderr $ match arg1
                          (:some v)
                            Some $ Op :process/stderr $ decode-log-event v
                          (:none) None
                        |process/error $ match arg1
                          (:some v)
                            Some $ Op :process/error $ decode-log-event v
                          (:none) None
                        |process/clear $ Some $ Op :process/clear
                        |process/finish $ match arg1
                          (:some v)
                            Some $ Op :process/finish $ decode-map-as v 'Number
                          (:none) None
                        |process/change-command $ match arg1
                          (:some v1)
                            match arg2
                              (:some v2)
                                Some $ Op :process/change-command (decode-map-as v1 'Number) (decode-map-as v2 'String)
                              (:none) None
                          (:none) None
                        |process/remove-dead $ match arg1
                          (:some v)
                            Some $ Op :process/remove-dead $ decode-map-as v 'Number
                          (:none) None
                        |process/shorten-content $ match arg1
                          (:some v)
                            Some $ Op :process/shorten-content $ decode-map-as v 'Number
                          (:none) None
                        |process/clear-history $ Some $ Op :process/clear-history
                        |workflow/create $ match arg1
                          (:some v)
                            Some $ Op :workflow/create $ decode-map-as v (Map Tag app.schema/DataValue)
                          (:none) None
                        |workflow/remove $ match arg1
                          (:some v)
                            Some $ Op :workflow/remove $ decode-map-as v 'String
                          (:none) None
                        |workflow/add-command $ match arg1
                          (:some v)
                            Some $ Op :workflow/add-command $ decode-map-as v (Map Tag app.schema/DataValue)
                          (:none) None
                        |workflow/remove-command $ match arg1
                          (:some v)
                            Some $ Op :workflow/remove-command $ decode-map-as v (List String)
                          (:none) None
                        |workflow/edit-command $ match arg1
                          (:some v)
                            let
                                xs $ decode-map-as v $ List app.schema/DataValue
                              Some $ Op :workflow/edit-command $ assert-type
                                []
                                  decode-map-as
                                    .unwrap $ get xs 0
                                    , 'String
                                  decode-map-as
                                    .unwrap $ get xs 1
                                    , 'String
                                  decode-map-as
                                    .unwrap $ get xs 2
                                    Map Tag String
                                Tuple String String $ Map Tag String
                          (:none) None
                        |workflow/edit $ match arg1
                          (:some v)
                            Some $ Op :workflow/edit $ decode-map-as v (Map Tag app.schema/DataValue)
                          (:none) None
                        _ None
                  _ None
              _ None
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Option Op
        'process $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def process
            assert-type
              {} (:title |) (:pid 0)
                :content $ []
                :started-at 0
                :alive? false
                :cwd |
                :command |
              Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
        'read-path $ %{} 'CodeEntry
          :doc "|Read an optional nested wire field. Missing paths and nil values return None."
          :code $ quote $ defn read-path (base path)
            match (respo.cursor/get-state-at base path)
              (:some value)
                if (absent? value) None $ Some $ decode-map-as value app.schema/DataValue
              (:none) None
          :examples $ []
          :schema $ quote $ Fn Input (List StateKey)
            -> $ Option DataValue
            :generics Input
            :open :decode
        'router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def router
            assert-type
              {} (:name None) (:title None)
                :data $ {}
                :router None
              Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
        'session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def session
            let
                default-router $ assert-type
                  {} (:name :home) (:data None) (:router None)
                  Map Tag DataValue
                empty-messages $ assert-type ({}) (Map Tag DataValue)
              assert-type
                {} (:user-id None) (:id None) (:nickname None) (:router default-router) (:messages empty-messages) (:enlarge-view None)
                Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
        'tag-fields $ %{} 'CodeEntry
          :doc "|Keep the Tag-keyed fields of a stored record. Some older storage files carry stray string keys in process records."
          :code $ quote $ defn tag-fields (record)
            filter-map-kv
              decode-map-as (normalize-data record) (Map app.schema/DataValue app.schema/DataValue)
              fn (field value)
                fn-type $ Fn DataValue DataValue $ -> (MapEntryDecision Tag DataValue)
                match field
                  (Tag k) (MapEntryDecision :keep k value)
                  _ $ MapEntryDecision :drop
          :examples $ []
          :schema $ quote $ Fn Input
            -> $ Map Tag DataValue
            :generics Input
          :tests $ [] $ %{} 'TestEntry (:name |drops-stray-string-keys)
            :code $ quote $ assert=
              {} $ :pid 1
              tag-fields $ {} (:pid 1) (|find 2)
            :tags $ #{} :unit
        'twig-key->state-key $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-key->state-key (k)
            match k
              (:tag s) (to-tag s)
              (:string s) s
              (:number n) n
          :examples $ []
          :schema $ quote $ Fn TwigKey (-> StateKey)
        'twig-val->data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-val->data (v)
            match v
              (:nil) None
              (:bool b) b
              (:number n) n
              (:string s) s
              (:tag s) (to-tag s)
              (:list items)
                map items $ fn (item)
                  fn-type $ Fn TwigVal $ -> DataValue
                  twig-val->data item
              (:map entries)
                let
                    init $ {}
                  foldl entries init $ fn (acc entry)
                    fn-type $ Fn (Map DataValue DataValue) TwigEntry $ -> (Map DataValue DataValue)
                    assoc acc
                      twig-key->state-key $ :key entry
                      twig-val->data $ :val entry
          :examples $ []
          :schema $ quote $ Fn TwigVal (-> DataValue)
        'user $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def user
            assert-type
              {} (:name None) (:id None) (:nickname None) (:avatar None) (:password None)
              Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
        'value-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn value-or (value fallback)
            let
                fb $ decode-map-as fallback app.schema/StatePayload
              if (absent? value) fb $ if (bool? value)
                if (decode-map-as value 'Bool) (decode-map-as value app.schema/StatePayload) fb
                decode-map-as value app.schema/StatePayload
          :examples $ []
          :schema $ quote $ Fn A B (-> StatePayload) (:generics A B) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-fallback)
            :code $ quote $ do
              assert= |fallback $ decode-map-as (value-or None |fallback) (quote String)
              assert= |fallback $ decode-map-as (value-or false |fallback) (quote String)
              assert= | $ decode-map-as (value-or | |fallback) (quote String)
              assert= ({})
                decode-map-as
                  value-or ({})
                    {} $ :x 1
                  Map Tag Number
        'workflow $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def workflow
            let
                empty-commands $ assert-type ({}) (Map Tag DataValue)
              assert-type
                {} (:id None) (:name None) (:base-dir |~/) (:commands empty-commands)
                Map Tag DataValue
          :examples $ []
          :schema $ quote $ Map Tag DataValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ recollect.edn-diff :refer $ TwigVal TwigKey TwigEntry TwigChange parse-patch-frame parse-twig-val format-patch-frame patch-twig-val
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map String TwigVal)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db (load-database!)
          :examples $ []
          :schema $ quote $ Ref schema/Database
        '*loop-trigger $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *loop-trigger None
          :examples $ []
          :schema $ quote $ Ref (Option js-ffi.node/NodeTimerHost)
        '*proxied-dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *proxied-dispatch! dispatch!
          :examples $ []
          :schema $ quote $ Ref
            Fn schema/Op String (-> Unit) (:features :io :js-ffi :state)
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Database)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :examples $ []
          :schema $ quote $ Ref (ReelState schema/Database)
        'check-version! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn check-version! ()
            let
                to-path $ js-cast fileURLToPath $ Fn JsObject (-> String) (:features :js-ffi)
                fetch-latest $ js-cast latest-version $ Fn String (-> js-ffi.shared/PromiseHost) (:features :js-ffi)
                pkg-path $ decode-map-as
                  path/join
                    to-path $ calcit.js/new js/URL |. js/import.meta.url
                    , |../package.json
                  , 'String
                pkg-json $ match
                  json:parse $ read-text! pkg-path
                  (:ok v) v
                  (:err err)
                    raise $ str "|Failed to parse package.json: " err
                pkg-map $ match pkg-json
                  (:object m) m
                  _ $ raise "|package.json must be a JSON object"
                version $ match (get pkg-map |version)
                  (:some v)
                    match v
                      (:string s) s
                      _ $ raise "|Invalid version in package.json"
                  (:none) (raise "|Missing version in package.json")
                package-name $ match (get pkg-map |name)
                  (:some v)
                    match v
                      (:string s) s
                      _ $ raise "|Invalid name in package.json"
                  (:none) (raise "|Missing name in package.json")
                version-promise $ fetch-latest package-name
              report-version! version-promise version
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $ random-uuid
                op-time $ unix-time-ms
              if config/dev? $ println |Dispatch! (str op) sid
              match
                try-js $ match op
                  (:effect/persist) (persist-db!)
                  (:effect/run d) (create-process! d dispatch-process! sid)
                  (:effect/kill pid) (kill-process! pid dispatch-process! sid)
                  _ $ do
                    reset! *reel $ reel-reducer @*reel updater op sid op-id op-time config/dev?
                    , &unit
                (:ok _) &unit
                (:err error)
                  do (js/console.error error) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op String (-> Unit) (:features :io :js-ffi :state)
        'dispatch-process! $ %{} 'CodeEntry
          :doc "|Send typed manager events through the same anonymous operation representation stored in the reel."
          :code $ quote $ defn dispatch-process! (op sid) (dispatch! op sid)
          :examples $ []
          :schema $ quote $ Fn schema/Op String (-> Unit) (:features :io :js-ffi :state)
        'load-database! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-database! ()
            let
                found? $ file-exists? storage-file
              println $ if found? |Found-local-EDN-data |Found-no-data
              if found?
                match
                  edn:parse $ read-text! storage-file
                  (:ok parsed)
                    schema/decode-database $ schema/edn->data parsed
                  (:err err)
                    raise $ str "|Failed to parse database EDN: " err
                , schema/database
          :examples $ []
          :schema $ quote $ Fn (-> schema/Database) (:features :io :js-ffi)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                port $ parse-port $ env-or |port
                  str $ :port config/site
                ui-url $ str |http://termina.mvc-works.org/?port= port
              run-server! port
              println |Server-started.-Open-UI-on- ui-url
            render-loop! *loop-trigger
            js/process.on |SIGINT $ fn ()
              fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
              on-exit!
            set-interval!
              fn () $ persist-db!
              , 60000
            when
              not= (env-or |NO_VERSION_CHECK |0) |1
              check-version!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! () (persist-db!) (println "|termina exit code is: 0") (exit! 0) &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                db $ :db @*reel
                processes $ :processes db
                stopped $ filter-map-kv processes $ fn (pid process)
                  fn-type $ Fn Number (Map Tag schema/DataValue)
                    -> $ MapEntryDecision Number $ Map Tag schema/DataValue
                  MapEntryDecision :keep pid $ assoc process :alive? false
                file-content $ format-twig-val $ schema/data->twig-val
                  schema/encode-database $ assoc
                    assoc db :sessions $ {}
                    , :processes stopped
              write-mildly! storage-file file-content
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated.") (reset! *proxied-dispatch! dispatch!)
            reset! *reel $ refresh-reel @*reel @*initial-db updater-from-record
            match @*loop-trigger
              (:some timer) (clear-timeout! timer)
              (:none) &unit
            render-loop! *loop-trigger
            sync-clients! @*reader-reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! (*loop)
            when
              not $ identical? @*reader-reel @*reel
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            reset! *loop $ Some $ set-timeout!
              fn () $ render-loop! *loop
              , 200
            , &unit
          :examples $ []
          :schema $ quote $ Fn
            Ref $ Option js-ffi.node/NodeTimerHost
            -> Unit
            :features :js-ffi :state
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            let
                server-cfg $ ws-edn.server/ServerConfig :host (env-get |HOST) :cert None :key None :class-mapper $ {}
                on-open $ fn (sid socket)
                  fn-type $ Fn String ws-edn.server/NodeWebSocketHost (-> Unit) (:features :io :js-ffi :state)
                  @*proxied-dispatch! (schema/Op :session/connect) sid
                  println "|New client."
                  , &unit
                on-data $ fn (sid action)
                  fn-type $ Fn String EdnValue (-> Unit) (:features :io :js-ffi :state)
                  match (schema/parse-server-op action)
                    (:some op) (@*proxied-dispatch! op sid)
                    (:none) (println "|Ignored unknown wire op:" action)
                  , &unit
                on-close $ fn (sid code)
                  fn-type $ Fn String Number (-> Unit) (:features :io :js-ffi :state)
                  println "|Client closed!"
                  @*proxied-dispatch! (schema/Op :session/disconnect) sid
                  , &unit
                on-error $ fn (error)
                  fn-type $ Fn JsObject (-> Unit) (:features :io :js-ffi :state)
                  js/console.error error
                  , &unit
                callbacks $ ws-edn.server/ServerCallbacks :on-listening None :on-open (Some on-open) :on-close (Some on-close) :on-error (Some on-error) :on-data $ Some on-data
              ws-edn.server/wss-serve-typed! port server-cfg callbacks
          :examples $ []
          :schema $ quote $ Fn Number (-> ws-edn.server/NodeWebSocketServerHost) (:features :io :js-ffi :state)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            read-storage-file $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            wss-each! $ fn (sid socket)
              fn-type $ Fn String ws-edn.server/NodeWebSocketHost (-> Unit) (:features :js-ffi)
              let
                  db $ :db reel
                  reel-length $ .len $ :records reel
                  session $ .unwrap-or
                    get (:sessions db) sid
                    {}
                  old-store $ get @*client-caches sid
                  new-store $ twig-container db session reel-length
                  new-twig $ schema/data->twig-val new-store
                  changes $ match old-store
                    (:none)
                      [] $ TwigChange :replace new-twig
                    (:some prev) (diff-twig-val prev new-twig)
                if
                  not $ empty? changes
                  do
                    wss-send! sid $ {} (:kind :patch)
                      :data $ format-patch-frame changes
                    swap! *client-caches assoc sid new-twig
              , &unit
          :examples $ []
          :schema $ quote $ Fn (ReelState schema/Database) (-> Unit) (:features :js-ffi :state)
        'updater-from-record $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater-from-record (db op sid op-id op-time)
            match (schema/parse-server-op op)
              (:some parsed-op)
                updater db parsed-op
                  decode-map-as (schema/edn->data sid) 'String
                  decode-map-as (schema/edn->data op-id) 'String
                  decode-map-as (schema/edn->data op-time) 'Number
              (:none) db
          :examples $ []
          :schema $ quote $ Fn schema/Database EdnValue EdnValue EdnValue EdnValue (-> schema/Database) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.updater :refer $ updater
            cumulo-reel.core :refer $ ReelState reel-reducer refresh-reel
            |node:fs :as fs
            |child_process :as cp
            |node:path :as path
            |latest-version :default latest-version
            |chalk :default chalk
            |node:url :refer $ fileURLToPath
            app.config :as config
            cumulo-util.file :refer $ write-mildly!
            app.twig.container :refer $ twig-container
            ws-edn.server :refer $ wss-serve! wss-send! wss-each!
            app.manager :refer $ create-process! kill-process!
            |url-parse :default url-parse
            js-ffi.node :refer $ env-or file-exists? read-text! set-timeout! clear-timeout! set-interval! exit! env-get
            app.runtime :refer $ read-storage-file parse-port report-version!
            js-ffi.shared :refer $ random-uuid
            recollect.edn-diff :refer $ TwigVal TwigChange diff-twig-val format-patch-frame format-twig-val
    'app.style $ %{} 'FileEntry
      :defs $ {}
        'button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def button
            merge ui/button $ {} $ :background-color :transparent
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'css-button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-button
            {}
              |button$0 $ {} $ :background-color :transparent
              |button$0:hover $ {} $ :background-color
                hsl 0 0 100 $ Some 0.06
          :examples $ []
          :schema $ quote String
        'input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def input
            merge ui/input $ {} $ :width 320
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def link
            decode-map-as
              {} (:text-decoration :underline) (:cursor :pointer)
                :color $ hsl 240 80 80
                :font-family ui/font-fancy
                :margin "|0 8px"
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def text
            decode-map-as
              {} (:padding "|0 8px") (:line-height |24px) (:min-height 24) (:display :inline-block) (:color :white)
              Map Tag respo-ui.schema/StyleValue
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.css :refer $ defstyle
    'app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session reel-length)
            let
                user-id? $ match (app.schema/field-or session :user-id None)
                  (String uid) (Some uid)
                  _ None
                logged-in? $ .some? user-id?
                router $ decode-map-as
                  .unwrap-or (get session :router) ({})
                  Map Tag app.schema/DataValue
                base-data $ assert-type
                  {} (:logged-in? logged-in?) (:session session) (:reel-length reel-length)
                  Map Tag app.schema/DataValue
                workflows $ :workflows db
                processes $ :processes db
                histories $ :histories db
                sessions $ :sessions db
                users $ :users db
              merge base-data $ match user-id?
                (:some uid)
                  let
                      user-map $ twig-user $ .unwrap-or (get users uid) ({})
                      router-name $ match (app.schema/field-or router :name :unknown)
                        (Tag k) k
                        _ :unknown
                      router-data $ assert-type
                        match router-name
                          :history $ assert-type
                            {} $ :histories histories
                            Map Tag app.schema/DataValue
                          :workflows $ assert-type
                            {} $ :workflows workflows
                            Map Tag app.schema/DataValue
                          :home $ assert-type
                            {} (:processes processes) (:workflows workflows)
                              :enlarge-view $ .unwrap-or (get session :enlarge-view) false
                            Map Tag app.schema/DataValue
                          :process $ let
                              process-id $ decode-map-as
                                .unwrap $ app.schema/read-path router $ [] :params :id
                                , 'Number
                              detail $ .unwrap-or (get processes process-id) ({})
                              dict $ filter-map-kv processes $ fn (k v)
                                fn-type $ Fn Number (Map Tag app.schema/DataValue)
                                  -> $ MapEntryDecision Number $ Map Tag app.schema/DataValue
                                MapEntryDecision :keep k $ dissoc v :content
                            assert-type
                              {} (:detail detail) (:dict dict)
                              Map Tag app.schema/DataValue
                          :profile $ twig-members sessions users
                          _ $ assert-type ({}) (Map Tag app.schema/DataValue)
                        , app.schema/DataValue
                      next-router $ assoc router :data router-data
                      color-str $ decode-map-as (color/randomColor) 'String
                    ->
                      assert-type ({}) (Map Tag app.schema/DataValue)
                      assoc :user user-map
                      assoc :router next-router
                      assoc :count $ count sessions
                      assoc :color color-str
                (:none)
                  assert-type ({}) (Map Tag app.schema/DataValue)
          :examples $ []
          :schema $ quote $ Fn app.schema/Database (Map Tag app.schema/DataValue) Number
            -> $ Map Tag app.schema/DataValue
            :features :js-ffi
            :open :decode
        'twig-members $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-members (sessions users)
            filter-map-kv sessions $ fn (sid session)
              fn-type $ Fn String (Map Tag app.schema/DataValue)
                -> $ MapEntryDecision String String
              match (get session :user-id)
                (:some raw-id)
                  match raw-id
                    (String uid)
                      let
                          user $ .unwrap-or (get users uid) ({})
                          name $ decode-map-as
                            .unwrap-or (get user :name) |unknown
                            , 'String
                        MapEntryDecision :keep sid name
                    _ $ MapEntryDecision :drop
                (:none) (MapEntryDecision :drop)
          :examples $ []
          :schema $ quote $ Fn
            Map String $ Map Tag app.schema/DataValue
            Map String $ Map Tag app.schema/DataValue
            -> $ Map String String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require
            app.twig.user :refer $ twig-user
            |randomcolor :as color
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user) (dissoc user :password)
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            -> $ Map Tag V
            :generics V
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user (:require)
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid op-id op-time)
              (:session/disconnect) (session/disconnect db sid op-id op-time)
              (:session/add-message message) (session/add-message db sid op-id message)
              (:session/remove-message d)
                session/remove-message db
                  decode-map-as
                    .unwrap $ get d :id
                    , 'String
                  , sid op-id op-time
              (:session/enlarge pid)
                session/enlarge db (Some pid) sid op-id op-time
              (:session/enlarge-clear) (session/enlarge db None sid op-id op-time)
              (:user/log-in d) (user/log-in db d sid op-id op-time)
              (:user/sign-up d) (user/sign-up db d sid op-id op-time)
              (:user/log-out) (user/log-out db sid)
              (:router/change d) (router/change db d sid op-id op-time)
              (:process/create d) (process/create db d sid op-id op-time)
              (:process/stdout event)
                process/stdout db (:pid event) (:data event) sid op-id op-time
              (:process/stderr event)
                process/stderr db (:pid event) (:data event) sid op-id op-time
              (:process/error event)
                process/error db (:pid event) (:data event) sid op-id op-time
              (:process/clear) (process/clear db)
              (:process/finish pid) (process/finish db pid sid op-id op-time)
              (:process/change-command pid next) (process/change-command db pid next sid op-id op-time)
              (:process/remove-dead pid) (process/remove-dead db pid sid op-id op-time)
              (:process/shorten-content pid) (process/shorten-content db pid)
              (:workflow/create d) (workflow/create-workflow db d sid op-id op-time)
              (:workflow/remove wid) (workflow/remove-workflow db wid sid op-id op-time)
              (:workflow/add-command d) (workflow/add-command db d sid op-id op-time)
              (:workflow/remove-command items)
                workflow/remove-command db
                  decode-map-as
                    .unwrap $ get items 0
                    , 'String
                  decode-map-as
                    .unwrap $ get items 1
                    , 'String
                  , sid op-id op-time
              (:workflow/edit-command item)
                workflow/edit-command db (nth item 0) (nth item 1)
                  assert-type (nth item 2) (Map Tag schema/DataValue)
                  , sid op-id op-time
              (:workflow/edit d) (workflow/edit-workflow db d sid op-id op-time)
              (:process/clear-history) (process/clear-history db)
              _ $ do (println "|Unknown op:" op) db
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Op String String Number (-> schema/Database) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.schema :as schema) (app.updater.process :as process) (app.updater.workflow :as workflow)
    'app.updater.process $ %{} 'FileEntry
      :defs $ {}
        'change-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change-command (db pid next sid op-id op-time)
            let
                procs $ :processes db
                current $ .unwrap-or (get procs pid) ({})
              assoc db :processes $ assoc procs pid $ assoc current :command next
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String String String Number (-> schema/Database)
        'clear $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear (db)
            assoc db :processes $ filter-map-kv (:processes db)
              fn (pid process)
                fn-type $ Fn Number (Map Tag schema/DataValue)
                  -> $ MapEntryDecision Number $ Map Tag schema/DataValue
                if
                  decode-map-as
                    .unwrap-or (get process :alive?) false
                    , 'Bool
                  MapEntryDecision :keep pid process
                  MapEntryDecision :drop
          :examples $ []
          :schema $ quote $ Fn schema/Database (-> schema/Database)
        'clear-history $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear-history (db)
            assoc db :histories $ []
          :examples $ []
          :schema $ quote $ Fn schema/Database (-> schema/Database)
        'create $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create (db op-data sid op-id op-time)
            let
                pid $ decode-map-as
                  .unwrap $ get op-data :pid
                  , 'Number
                command $ decode-map-as
                  .unwrap $ get op-data :command
                  , 'String
                cwd $ decode-map-as
                  .unwrap $ get op-data :cwd
                  , 'String
                title $ app.schema/field-or op-data :title None
                process $ merge schema/process op-data $ assert-type
                  {} (:pid pid) (:command command) (:cwd cwd) (:title title) (:started-at op-time) (:alive? true)
                  Map Tag schema/DataValue
                history $ merge schema/history $ assert-type
                  {} (:command command) (:cwd cwd) (:started-at op-time) (:id op-id) (:title title)
                  Map Tag schema/DataValue
              assoc
                assoc db :processes $ assoc (:processes db) pid process
                , :histories $ conj (:histories db) history
          :examples $ []
          :schema $ quote $ Fn schema/Database (Map Tag schema/DataValue) String String Number (-> schema/Database)
        'error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn error (db pid data sid op-id op-time)
            let
                processes $ :processes db
                process $ .unwrap-or (get processes pid) ({})
                content $ decode-map-as
                  .unwrap-or (get process :content) ([])
                  List $ Map Tag app.schema/DataValue
                entry $ assert-type
                  {} (:type :error) (:data data)
                  Map Tag schema/DataValue
              assoc db :processes $ assoc processes pid $ assoc process :content (conj content entry)
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String String String Number (-> schema/Database)
        'finish $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn finish (db op-data sid op-id op-time)
            let
                procs $ :processes db
                current $ .unwrap-or (get procs op-data) ({})
              assoc db :processes $ assoc procs op-data $ assoc current :alive? false
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String String Number (-> schema/Database)
        'remove-dead $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-dead (db op-data sid op-id op-time)
            if
              not $ decode-map-as
                .unwrap-or
                  app.schema/read-path (:processes db) ([] op-data :alive?)
                  , false
                , 'Bool
              assoc db :processes $ dissoc (:processes db) op-data
              , db
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String String Number (-> schema/Database)
        'shorten-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn shorten-content (db op-data)
            let
                processes $ :processes db
              match (get processes op-data)
                (:none) db
                (:some process)
                  assoc db :processes $ assoc processes op-data $ assoc process :content ([])
          :examples $ []
          :schema $ quote $ Fn schema/Database Number (-> schema/Database)
        'stderr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn stderr (db pid data sid op-id op-time)
            let
                processes $ :processes db
                process $ .unwrap-or (get processes pid) ({})
                content $ decode-map-as
                  .unwrap-or (get process :content) ([])
                  List $ Map Tag app.schema/DataValue
                entry $ assert-type
                  {} (:type :stderr) (:data data)
                  Map Tag schema/DataValue
              assoc db :processes $ assoc processes pid $ assoc process :content (conj content entry)
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String String String Number (-> schema/Database)
        'stdout $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn stdout (db pid data sid op-id op-time)
            let
                processes $ :processes db
                process $ .unwrap-or (get processes pid) ({})
                content $ decode-map-as
                  .unwrap-or (get process :content) ([])
                  List $ Map Tag app.schema/DataValue
                entry $ assert-type
                  {} (:type :stdout) (:data data)
                  Map Tag schema/DataValue
              assoc db :processes $ assoc processes pid $ assoc process :content (conj content entry)
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String String String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.process
          :require $ app.schema :as schema
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db op-data sid op-id op-time)
            let
                sessions $ :sessions db
                current $ .unwrap-or (get sessions sid) ({})
              assoc db :sessions $ assoc sessions sid $ assoc current :router op-data
          :examples $ []
          :schema $ quote $ Fn app.schema/Database (Map Tag app.schema/DataValue) String String Number (-> app.schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'add-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-message (db sid message-id text)
            let
                sessions $ :sessions db
                session $ .unwrap-or (get sessions sid) ({})
                messages $ decode-map-as
                  .unwrap-or (get session :messages) ({})
                  Map String $ Map Tag app.schema/DataValue
                msg $ assert-type
                  {} (:id message-id) (:text text)
                  Map Tag schema/DataValue
              assoc db :sessions $ assoc sessions sid $ assoc session :messages (assoc messages message-id msg)
          :examples $ []
          :schema $ quote $ Fn schema/Database String String String (-> schema/Database)
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid op-id op-time)
            assoc db :sessions $ assoc (:sessions db) sid $ merge schema/session
              {} $ :id sid
          :examples $ []
          :schema $ quote $ Fn schema/Database String String Number (-> schema/Database)
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid op-id op-time)
            assoc db :sessions $ dissoc (:sessions db) sid
          :examples $ []
          :schema $ quote $ Fn schema/Database String String Number (-> schema/Database)
        'enlarge $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn enlarge (db target sid op-id op-time)
            let
                sessions $ :sessions db
                current $ .unwrap-or (get sessions sid) ({})
              assoc db :sessions $ match target
                (:some pid)
                  assoc sessions sid $ assoc current :enlarge-view pid
                (:none)
                  assoc sessions sid $ dissoc current :enlarge-view
          :examples $ []
          :schema $ quote $ Fn schema/Database (Option Number) String String Number (-> schema/Database)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db message-id sid op-id op-time)
            let
                sessions $ :sessions db
                session $ .unwrap-or (get sessions sid) ({})
                messages $ decode-map-as
                  .unwrap-or (get session :messages) ({})
                  Map String $ Map Tag app.schema/DataValue
              assoc db :sessions $ assoc sessions sid $ assoc session :messages (dissoc messages message-id)
          :examples $ []
          :schema $ quote $ Fn schema/Database String String String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'hash-password $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn hash-password (password)
            let
                run-md5 $ js-cast md5 $ Fn String (-> String) (:features :js-ffi)
              run-md5 password
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db credentials sid op-id op-time)
            assert "|Login requires username and password" $ = (count credentials) 2
            let
                username $ .unwrap $ get credentials 0
                password $ .unwrap $ get credentials 1
                maybe-user $ find
                  &set:to-list $ distinct-values $ :users db
                  fn (user)
                    fn-type $ Fn (Map Tag app.schema/DataValue) (-> Bool)
                    = username $ decode-map-as
                      .unwrap $ get user :name
                      , 'String
              match maybe-user
                (:some user)
                  if
                    = (hash-password password)
                      decode-map-as
                        .unwrap $ get user :password
                        , 'String
                    let
                        sessions $ :sessions db
                        current $ .unwrap-or (get sessions sid) ({})
                        uid $ decode-map-as
                          .unwrap $ get user :id
                          , 'String
                      assoc db :sessions $ assoc sessions sid $ assoc current :user-id uid
                    add-message db sid op-id $ str "|Wrong password for " username
                (:none)
                  add-message db sid op-id $ str "|No user named: " username
          :examples $ []
          :schema $ quote $ Fn app.schema/Database (List String) String String Number (-> app.schema/Database)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db sid)
            let
                sessions $ :sessions db
                current $ .unwrap-or (get sessions sid) ({})
              assoc db :sessions $ assoc sessions sid $ assoc current :user-id None
          :examples $ []
          :schema $ quote $ Fn app.schema/Database String (-> app.schema/Database)
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db credentials sid op-id op-time)
            assert "|Signup requires username and password" $ = (count credentials) 2
            let
                username $ .unwrap $ get credentials 0
                password $ .unwrap $ get credentials 1
                maybe-user $ find
                  &set:to-list $ distinct-values $ :users db
                  fn (user)
                    fn-type $ Fn (Map Tag app.schema/DataValue) (-> Bool)
                    = username $ decode-map-as
                      .unwrap $ get user :name
                      , 'String
              if (.some? maybe-user)
                add-message db sid op-id $ str |Name-is-taken:- username
                let
                    prev-sessions $ :sessions db
                    current $ .unwrap-or (get prev-sessions sid) ({})
                    sessions $ assoc prev-sessions sid $ assoc current :user-id op-id
                    users $ assoc (:users db) op-id $ assert-type
                      {} (:id op-id) (:name username) (:nickname username)
                        :password $ hash-password password
                        :avatar None
                      Map Tag app.schema/DataValue
                  assoc (assoc db :sessions sessions) :users users
          :examples $ []
          :schema $ quote $ Fn app.schema/Database (List String) String String Number (-> app.schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require (|md5 :default md5)
            app.updater.session :refer $ add-message
    'app.updater.workflow $ %{} 'FileEntry
      :defs $ {}
        'add-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn add-command (db op-data sid op-id op-time)
            let
                id $ decode-map-as
                  .unwrap $ get op-data :workflow-id
                  , 'String
                draft $ decode-map-as
                  .unwrap $ get op-data :draft
                  Map Tag app.schema/DataValue
                workflows $ :workflows db
                workflow $ .unwrap-or (get workflows id) ({})
                commands $ decode-map-as
                  .unwrap-or (get workflow :commands) ({})
                  Map String $ Map Tag app.schema/DataValue
              assoc db :workflows $ assoc workflows id $ assoc workflow :commands
                assoc commands op-id $ assoc draft :id op-id
          :examples $ []
          :schema $ quote $ Fn schema/Database (Map Tag schema/DataValue) String String Number (-> schema/Database)
        'create-workflow $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create-workflow (db op-data sid op-id op-time)
            let
                name $ decode-map-as
                  .unwrap-or (get op-data :name) |
                  , 'String
                base-dir $ decode-map-as
                  .unwrap-or (get op-data :base-dir) |~/
                  , 'String
                command $ merge schema/command $ assert-type
                  {} (:id op-id) (:title name) (:path base-dir) (:code "|echo nothing yet")
                  Map Tag schema/DataValue
                commands-map $ assert-type
                  {} $ op-id command
                  Map schema/DataValue schema/DataValue
                workflow $ merge schema/workflow $ assert-type
                  {} (:id op-id) (:name name) (:base-dir base-dir) (:commands commands-map)
                  Map Tag schema/DataValue
              assoc db :workflows $ assoc (:workflows db) op-id workflow
          :examples $ []
          :schema $ quote $ Fn schema/Database (Map Tag schema/DataValue) String String Number (-> schema/Database)
        'edit-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edit-command (db workflow-id command-id changes sid op-id op-time)
            let
                workflows $ :workflows db
                workflow $ .unwrap-or (get workflows workflow-id) ({})
                commands $ decode-map-as
                  .unwrap-or (get workflow :commands) ({})
                  Map String $ Map Tag app.schema/DataValue
                command $ .unwrap-or (get commands command-id) ({})
              assoc db :workflows $ assoc workflows workflow-id $ assoc workflow :commands
                assoc commands command-id $ merge command changes
          :examples $ []
          :schema $ quote $ Fn schema/Database String String (Map Tag schema/DataValue) String String Number (-> schema/Database)
        'edit-workflow $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edit-workflow (db changes sid op-id op-time)
            let
                id $ decode-map-as
                  .unwrap $ get changes :id
                  , 'String
                workflow $ .unwrap-or
                  get (:workflows db) id
                  {}
              assoc db :workflows $ assoc (:workflows db) id $ merge workflow changes
          :examples $ []
          :schema $ quote $ Fn schema/Database (Map Tag schema/DataValue) String String Number (-> schema/Database)
        'remove-command $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-command (db workflow-id command-id sid op-id op-time)
            let
                workflows $ :workflows db
                workflow $ .unwrap-or (get workflows workflow-id) ({})
                commands $ decode-map-as
                  .unwrap-or (get workflow :commands) ({})
                  Map String $ Map Tag app.schema/DataValue
              assoc db :workflows $ assoc workflows workflow-id $ assoc workflow :commands (dissoc commands command-id)
          :examples $ []
          :schema $ quote $ Fn schema/Database String String String String Number (-> schema/Database)
        'remove-workflow $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-workflow (db op-data sid op-id op-time)
            assoc db :workflows $ dissoc (:workflows db) op-data
          :examples $ []
          :schema $ quote $ Fn schema/Database String String String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.workflow
          :require $ app.schema :as schema
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'TextInputEvent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion TextInputEvent respo.schema/RespoEvent
            Map Tag $ JsNullish String
          :examples $ []
          :schema $ quote UnionDef
        'clear-current-route! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear-current-route! (store dispatch!)
            let
                router $ decode-map-as
                  .unwrap-or (get store :router) ({})
                  Map Tag app.schema/DataValue
                router-name $ match (app.schema/field-or router :name :unknown)
                  (Tag k) k
                  _ :unknown
              match router-name
                :home $ let
                    session $ decode-map-as
                      .unwrap-or (get store :session) ({})
                      Map Tag app.schema/DataValue
                  dispatch! $ app.schema/Op :process/clear
                  match
                    app.schema/optional-process-id $ app.schema/field-or session :enlarge-view None
                    (:none) &unit
                    (:some pid)
                      dispatch! $ app.schema/Op :process/shorten-content pid
                :history $ dispatch! $ app.schema/Op :process/clear-history
                :process $ match
                  app.schema/read-path router $ [] :params :id
                  (:none) &unit
                  (:some pid)
                    dispatch! $ app.schema/Op :process/shorten-content $ decode-map-as pid 'Number
                _ $ println "|no thing to clear in" router-name
            , &unit
          :examples $ []
          :schema $ quote $ Fn (Map Tag app.schema/DataValue)
            Fn app.schema/Op $ -> Unit
            -> Unit
            :features :io
        'event-value $ %{} 'CodeEntry
          :doc "|Text value of an input event. Respo passes a RespoEvent struct; tests and legacy callers pass a map."
          :code $ quote $ defn event-value (event)
            match event
              (respo.schema/RespoEvent input)
                let
                    value $ :value input
                  if (js-nullish? value) | $ decode-map-as value 'String
              (Map fields)
                match (get fields :value)
                  (:some value)
                    if (js-nullish? value) | $ decode-map-as value 'String
                  (:none) |
          :examples $ []
          :schema $ quote $ Fn TextInputEvent (-> String) (:features :js-ffi) (:open :decode)
        'join-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn join-path (xs ys)
            if
              =
                .unwrap-or (first ys) |
                , |/
              , ys $ let
                  absolute? $ =
                    .unwrap-or (first xs) |
                    , |/
                  new-path $ join-segments ([])
                    concat (split xs |/) (split ys |/)
                if absolute? (str |/ new-path) new-path
          :examples $ []
          :schema $ quote $ Fn String String (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |existing-path-cases)
            :code $ quote $ do
              assert= (join-path | |) |
              assert= (join-path |/ |) |/
              assert= (join-path | |/) |/
              assert= (join-path |a |b) |a/b
              assert= (join-path |a |../b) |b
              assert= (join-path |a |./b) |a/b
              assert= (join-path |a/ |./b) |a/b
        'join-segments $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn join-segments (acc xs)
            if (empty? xs) (join-string acc |/)
              let
                  cursor $ .unwrap-or (first xs) |
                  next-acc $ cond
                      = cursor |.
                      , acc
                    (= cursor |..) (butlast acc)
                    (= cursor |) acc
                    true $ conj acc cursor
                recur next-acc $ rest xs
          :examples $ []
          :schema $ quote $ Fn (List String) (List String) (-> String)
        'websocket-url $ %{} 'CodeEntry (:doc "|纯地址选择的浏览器 JS 实现；不连接网络，不把 url-parse 对象强转为自定义宿主。")
          :code $ quote $ defn websocket-url (href default-port) (raise "|URL parsing requires JavaScript")
          :examples $ []
          :ffi $ {} (:target :browser)
            :js $ {}
              :inline "|(href, defaultPort) => { const parsed = urlParsePackage.default(href, true); const host = Object.hasOwn(parsed.query, \"host\") ? parsed.query.host : parsed.hostname; const port = Object.hasOwn(parsed.query, \"port\") ? parsed.query.port : String(defaultPort); if (typeof host !== \"string\" || typeof port !== \"string\") { throw new TypeError(\"url-parse address fields must be strings\"); } return \"ws://\" + host + \":\" + port; }"
              :modules $ {} $ :urlParsePackage |url-parse
          :schema $ quote $ Fn String Number (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
