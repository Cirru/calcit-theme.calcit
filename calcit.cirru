
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |calcit-theme
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'calcit-theme.main/main!) (:mode :js) (:reload-fn 'calcit-theme.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/
      :type-slots $ {} $ :dispatch-op 'calcit-theme.schema/Op
  :files $ {}
    'calcit-theme.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                states $ :states $ :store reel
                data $ decode-map-as
                  parse-cirru-list $ slurp |examples/demo.cirru
                  List calcit-theme.schema/CirruNode
              div
                {} $ :class-name css-body
                render-expr data
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control
                  , None
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State calcit-theme.schema/Op calcit-theme.types/StoreData)
            Fn reel.typed/Control (-> Unit) (:features :state)
            -> respo.schema/Component
            :features :state
        'css-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-body
            {} $ |$0 $ merge ui/global ui/fullscreen
              {} $ :background-color :black
          :examples $ []
          :schema $ quote String
        'slurp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro slurp (file)
            read-file $ str file
          :examples $ []
          :schema $ quote $ Macro (Expr String)
            -> $ Expr String
            :capabilities :fs-read
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.comp.container
          :require
            respo.util.format :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> <> div button textarea span
            respo.css :refer $ defstyle
            reel.comp.reel :refer $ comp-typed-reel
            calcit-theme.config :refer $ dev?
            calcit-theme.comp.expr :refer $ comp-expr render-expr
    'calcit-theme.comp.expr $ %{} 'FileEntry
      :defs $ {}
        '*highlight $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *highlight None
          :examples $ []
          :schema $ quote $ Ref (Option HighlightElementHost) (:open :cache)
        'DomTokenListHost $ %{} 'CodeEntry
          :doc "|DOMTokenList operations used by the hover highlighter."
          :code $ quote $ deftrait DomTokenListHost
            .add! $ Fn calcit-theme.comp.expr/DomTokenListHost String $ -> Unit
            .remove! $ Fn calcit-theme.comp.expr/DomTokenListHost String $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:add! |add) (:remove! |remove)
          :schema $ quote Trait
        'HighlightElementHost $ %{} 'CodeEntry
          :doc "|DOM element surface used by the hover highlighter."
          :code $ quote $ deftrait HighlightElementHost (:tag-name 'String) (:class-list 'calcit-theme.comp.expr/DomTokenListHost)
            .add-event-listener! $ Fn calcit-theme.comp.expr/HighlightElementHost String
              Fn calcit-theme.comp.expr/HighlightEventHost $ -> Unit
              -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:add-event-listener! |addEventListener) (:class-list |classList) (:tag-name |tagName)
          :schema $ quote Trait
        'HighlightEventHost $ %{} 'CodeEntry
          :doc "|Mouse event surface used by the hover highlighter."
          :code $ quote $ deftrait HighlightEventHost (:target 'calcit-theme.comp.expr/HighlightElementHost) (:current-target 'calcit-theme.comp.expr/HighlightElementHost)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :current-target |currentTarget
          :schema $ quote Trait
        'comp-expr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-expr (expr tailing? root? inline?)
            [] (effect-highlight root?)
              keyed->
                {} (:class-name css-expr)
                  :style $ theme/decorate-expr tailing? inline? root?
                  :on-mousedown $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                      :features :js-ffi
                    handle-active-event! e true
                  :on-mouseup $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn *dispatch-op $ -> Unit
                      -> Unit
                      :features :js-ffi
                    handle-active-event! e false
                loop
                    acc $ []
                    xs expr
                    idx 0
                    prev-kind :leaf
                  hint-fn $ Fn (List respo.schema/ChildPair) (List calcit-theme.schema/CirruNode) Number Tag $ -> (List respo.schema/ChildPair)
                  match (destruct-list xs)
                    (:none) acc
                    (:some head tail)
                      match head
                        (String head)
                          recur
                            conj acc $ keyed-component idx $ comp-leaf head (&= 0 idx)
                            , tail (inc idx) :leaf
                        (List children)
                          if
                            and
                              = 1 $ .len children
                              match (first children)
                                (:some first-child) (calcit-theme.comp.expr/token-node? first-child)
                                (:none) false
                            recur
                              conj acc $ keyed-component idx $ comp-expr children false false true
                              , tail (inc idx) :leaf
                            let
                                size $ .len children
                                simple? $ every? children calcit-theme.comp.expr/token-node?
                                layout-kind $ if simple?
                                  match prev-kind
                                    :leaf $ if (> size 6) :expr :inline-expr
                                    :inline-expr $ if (> size 2) :expr :inline-expr
                                    :expr :expr
                                    _ $ raise "|Unexpected layout kind"
                                  , :expr
                              recur
                                conj acc $ keyed-component idx $ comp-expr children
                                  = (inc idx) (.len expr)
                                  , false (= layout-kind :inline-expr)
                                , tail (inc idx) layout-kind
          :examples $ []
          :schema $ quote $ Fn (List calcit-theme.schema/CirruNode) Bool Bool Bool (-> respo.schema/Component) (:features :js-ffi :state)
        'comp-leaf $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-leaf (x head?)
            div
              {} (:class-name css-leaf)
                :style $ theme/decorate-leaf x head?
              <> x
          :examples $ []
          :schema $ quote $ Fn String Bool (-> respo.schema/Component)
        'css-expr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-expr
            {} (|& theme/style-expr)
              |&.on-hover $ {} $ :border-color
                hsl 0 0 100 $ Some 0.7
              |&.on-active $ {} $ :transform "|translate(1px,0px)"
          :examples $ []
          :schema $ quote String
        'css-leaf $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle css-leaf
            {} (|& theme/style-leaf)
              |& $ {} $ :user-select :text
              |&:hover $ {} $ :background-color
                hsl 0 0 100 $ Some 0.1
              |&:active $ {} $ :transform "|translate(1px, 0px)"
          :examples $ []
          :schema $ quote String
        'effect-highlight $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-highlight (root?) (action el at?)
            if root? $ if (= action :mount) (register-hover! el *highlight)
          :examples $ []
          :schema $ quote $ Fn Bool (-> respo.schema/Effect) (:features :js-ffi :state)
        'handle-active-event! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-active-event! (e active?)
            let
                event $ js-cast (:event e) HighlightEventHost
                target $ .-target event
              if
                identical? target $ .-current-target event
                if active?
                  .add! (.-class-list target) |on-active
                  .remove! (.-class-list target) |on-active
              , &unit
          :examples $ []
          :schema $ quote $ Fn respo.schema/RespoEvent Bool (-> Unit) (:features :js-ffi)
        'handle-hover! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-hover! (*highlight event)
            let
                t $ js-cast (.-target event) HighlightElementHost
              when
                = |DIV $ .-tag-name t
                if
                  and (@*highlight .some?)
                    not $ identical? t $ @*highlight .unwrap
                  .remove!
                    .-class-list $ @*highlight .unwrap
                    , |on-hover
                .add! (.-class-list t) |on-hover
                reset! *highlight $ Some t
              , &unit
          :examples $ []
          :schema $ quote $ Fn
            Ref $ Option HighlightElementHost
            , HighlightEventHost (-> Unit) (:features :js-ffi :state)
        'register-hover! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn register-hover! (el *highlight)
            .add-event-listener! (js-cast el HighlightElementHost) |mouseover $ fn (event) (handle-hover! *highlight event)
          :examples $ []
          :schema $ quote $ Fn respo.dom/DomElement
            Ref $ Option HighlightElementHost
            -> Unit
            :features :js-ffi :state
        'render-expr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-expr (data) (comp-expr data false true false)
          :examples $ []
          :schema $ quote $ Fn (List calcit-theme.schema/CirruNode) (-> respo.schema/Component) (:features :state)
        'token-node? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn token-node? (node)
            match node
              (String _token) true
              (List _children) false
          :examples $ []
          :schema $ quote $ Fn calcit-theme.schema/CirruNode (-> Bool)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.comp.expr
          :require
            respo-ui.core :refer $ hsl
            respo.core :refer $ defcomp keyed-> keyed-component <> div button textarea span defeffect
            respo.css :refer $ defstyle
            respo.comp.space :refer $ =<
            calcit-theme.config :refer $ dev?
            calcit-theme.theme :as theme
    'calcit-theme.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $
              get-env |mode
              , .unwrap-or |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:title "|Calcit Theme") (:icon |http://cdn.tiye.me/logo/cirru.png) (:storage-key |calcit-theme)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.config
    'calcit-theme.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            reel.typed/State :base schema/store :store schema/store :records ([]) :pointer None :stopped? false :display? false :merged? false
          :examples $ []
          :schema $ quote $ Ref (reel.typed/State schema/Op calcit-theme.types/StoreData) (:open :cache)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (action)
            reset! *reel $ reel.typed/record-op updater @*reel action (generate-id!) (js-ffi.shared/now-ms)
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                raw $ browser/storage-get $
                  get config/site :storage-key
                  , .unwrap
              when (raw .some?)
                match
                  try-parse-cirru-edn-as (raw .unwrap) calcit-theme.types/PersistedStoreData
                  (:ok parsed)
                    dispatch! $ schema/Op :hydrate-storage $ calcit-theme.types/restore-store parsed
                  (:err _msg) &unit
            render-app!
            add-watch! *reel :changes $ fn (_reel _prev) (render-app!) &unit
            listen-devtools! |a on-control!
            browser/add-event-listener! |beforeunload $ fn (_event) (persist-storage!)
            repeat! 60 persist-storage!
            println "|App started."
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            (respo.ffi.browser/query-selector |.app) .unwrap
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control)
            reset! *reel $ reel.typed/apply-control updater @*reel control
            , &unit
          :examples $ []
          :schema $ quote $ Fn reel.typed/Control (-> Unit) (:features :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            browser/storage-set!
                get config/site :storage-key
                , .unwrap
              format-cirru-edn $ :store @*reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!) (remove-watch! *reel :changes)
                add-watch! *reel :changes $ fn (_reel _prev) (render-app!) &unit
                reset! *reel $ reel.typed/refresh updater @*reel schema/store
                println "|Code updated."
                (js-cast hud! (Fn String String (-> Unit)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit)))
                , |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'repeat! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn repeat! (duration cb)
            browser/set-timeout!
              fn () (cb) (repeat! duration cb)
              * duration 1000
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn (-> Unit) (:features :state)
            -> Unit
            :features :state
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.main
          :require
            respo.core :refer $ render-with! clear-cache! realize-ssr!
            calcit-theme.comp.container :refer $ comp-container
            calcit-theme.updater :refer $ updater
            calcit-theme.schema :as schema
            reel.util :refer $ listen-devtools!
            calcit-theme.config :as config
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            js-ffi.browser :as browser
    'calcit-theme.schema $ %{} 'FileEntry
      :defs $ {}
        'CirruNode $ %{} 'CodeEntry
          :doc "|Cirru 源码节点仅为 token String 或递归 List；Number/Bool/nil 字面量保留为文本，不是运行时节点。"
          :code $ quote $ defunion CirruNode String (List calcit-theme.schema/CirruNode)
          :examples $ []
          :schema $ quote UnionDef
          :tests $ [] $ %{} 'TestEntry (:name |recursive-source-tree-boundary)
            :code $ quote $ let
                tree $ decode-map-as
                  [] |defn $ [] |main! $ []
                  List calcit-theme.schema/CirruNode
              assert=
                [] |defn $ [] |main! $ []
                , tree
              assert= :rejected $ try
                do
                  decode-map-as
                    [] $ [] 1
                    List calcit-theme.schema/CirruNode
                  , :accepted
                fn (_error)
                  hint-fn $ Fn String $ -> Tag
                  , :rejected
              , &unit
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :set-viewer-content (List respo.schema/CoordKey) String
            :content String
            :hydrate-storage calcit-theme.types/StoreData
          :examples $ []
          :schema $ quote EnumDef
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            calcit-theme.types/StoreData :states ({}) :content |
          :examples $ []
          :schema $ quote calcit-theme.types/StoreData
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.schema
    'calcit-theme.theme $ %{} 'FileEntry
      :defs $ {}
        'ExprStyleValue $ %{} 'CodeEntry (:doc "|decorate-expr 实际生成的有限 CSS 值，不扩张为任意对象。")
          :code $ quote $ defunion ExprStyleValue String Number Tag
          :examples $ []
          :schema $ quote UnionDef
        'decorate-expr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decorate-expr (tailing? inline? root?)
            cond
              root? $ {} (:display :inline-block) (:margin-bottom 0)
              tailing? $ {} (:display :inline-block) (:margin-bottom 0)
              inline? $ {} (:display :inline-block) (:border-width "|0 0 1px 0px") (:padding "|2px 4px") (:margin-bottom 0)
              true $ {}
          :examples $ []
          :schema $ quote $ Fn Bool Bool Bool
            -> $ Map Tag ExprStyleValue
        'decorate-leaf $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decorate-leaf (text leading?)
            cond
                starts-with? text |:
                {} $ :color $ hsl 240 30 64
              (or (starts-with? text "|\"") (starts-with? text ||))
                if (includes? text "| ")
                  {}
                    :color $ hsl 120 60 56
                    :background-color $ hsl 0 0 100 0.12
                  {} $ :color $ hsl 120 60 56
              (starts-with? text "|#\"")
                {} $ :color $ hsl 300 60 56
              (or (= text |true) (= text |false))
                {} $ :color $ hsl 250 50 60
              (= text |nil)
                {} $ :color $ hsl 310 60 40
              (number-prefix? text)
                {} $ :color $ hsl 300 70 40
              leading? $ {} $ :color (hsl 40 85 60)
              true $ {}
          :examples $ []
          :schema $ quote $ Fn String Bool
            -> $ Map Tag String
        'expr-simple? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn expr-simple? (expr)
            and (every? expr string?)
              < (expr .len) 6
          :examples $ []
          :schema $ quote $ Fn (List Tag) (-> Bool)
        'number-prefix? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn number-prefix? (text)
            let
                first-char $
                  get text 0
                  , .unwrap-or |
                digit $ if (= first-char |-)
                  (get text 1) .unwrap-or |
                  , first-char
              and (not= digit |)
                (str-find-index |0123456789 digit) .some?
          :examples $ []
          :schema $ quote $ Fn String (-> Bool)
          :tests $ [] $ %{} 'TestEntry (:name |recognizes-decimal-prefix)
            :code $ quote $ do
              is= true $ number-prefix? |7foo
              is= true $ number-prefix? |-9
              is= false $ number-prefix? |abc
              is= false $ number-prefix? |-
              is= false $ number-prefix? |
            :tags $ #{} :theme :unit
        'style-expr $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-expr
            {} (:display |block) (:border-radius |8px) (:color |white) (:vertical-align |top) (:padding "|4px 4px 0px 8px") (:margin-left |8px) (:margin-bottom |4px) (:transition-duration |240ms) (:transition-property |border-color) (:border-width "|0 0 0 1px") (:border-style |solid)
              :border-color $ hsl 0 0 100 0.3
              :min-height |24px
              :min-width |8px
              :user-select |none
          :examples $ []
          :schema $ quote $ Map Tag String
        'style-leaf $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-leaf
            {} (:display |inline-block) (:vertical-align |top) (:font-family ui/font-code) (:margin "|0 4px") (:padding "|0 4px")
              :color $ hsl 200 14 60
              :border-radius |4px
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.theme
          :require (respo-ui.core :as ui)
            respo.util.format :refer $ hsl
            calcit.test :refer $ is=
    'calcit-theme.types $ %{} 'FileEntry
      :defs $ {}
        'PersistedStoreData $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct PersistedStoreData
            :states $ Map respo.schema/CoordKey EdnValue
            :content String
          :examples $ []
          :schema $ quote StructDef
        'StoreData $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct StoreData
            :states $ Map respo.schema/CoordKey respo.schema/StateValue
            :content String
          :examples $ []
          :schema $ quote StructDef
        'restore-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn restore-store (data)
            match (try-struct->map data)
              (:some fields)
                struct-match data (StoreData checked checked)
                  _ _other $ StoreData :states
                    match (get fields :states)
                      (:some raw-states)
                        filter-map-kv
                          decode-map-as raw-states $ Map Dynamic Dynamic
                          fn (k v)
                            hint-fn $ Fn Dynamic Dynamic
                              -> $ MapEntryDecision respo.schema/CoordKey respo.schema/StateValue
                              :features :erased-cache :js-ffi
                              :open :decode
                            MapEntryDecision :keep (decode-map-as k respo.schema/CoordKey) (respo.schema/state-value v)
                      (:none) ({})
                    , :content $ decode-map-as
                      .unwrap $ get fields :content
                      quote String
              (:none)
                let
                    fields $ decode-map-as data $ Map Tag Dynamic
                  StoreData :states
                    match (get fields :states)
                      (:some raw-states)
                        filter-map-kv
                          decode-map-as raw-states $ Map Dynamic Dynamic
                          fn (k v)
                            hint-fn $ Fn Dynamic Dynamic
                              -> $ MapEntryDecision respo.schema/CoordKey respo.schema/StateValue
                              :features :erased-cache :js-ffi
                              :open :decode
                            MapEntryDecision :keep (decode-map-as k respo.schema/CoordKey) (respo.schema/state-value v)
                      (:none) ({})
                    , :content $ decode-map-as
                      .unwrap $ get fields :content
                      quote String
          :examples $ []
          :schema $ quote $ Fn T (-> StoreData) (:generics T) (:features :erased-cache :js-ffi) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-map-and-store-roundtrip)
            :code $ quote $ let
                legacy $ {}
                  :states $ {}
                  :content "|saved 🐈"
                store $ restore-store legacy
                persisted $ PersistedStoreData :states ({}) :content $ :content store
                restored $ match
                  try-parse-cirru-edn-as (format-cirru-edn persisted) PersistedStoreData
                  (:ok parsed) (restore-store parsed)
                  (:err msg) (raise msg)
                bad? $ ref false
              assert= (:content store) "|saved 🐈"
              assert= store restored
              assert=
                identical? store $ restore-store store
                , true
              try
                restore-store $ {}
                  :states $ {}
                  :content 42
                fn (error) (reset! bad? true)
              assert= @bad? true
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.types
          :require $ respo.schema :as respo.schema
    'calcit-theme.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:set-viewer-content cursor content)
                assoc store :states $ update-state-map (:states store) cursor $ {} (:content content)
              (:content content) (assoc store :content content)
              (:hydrate-storage stored) stored
          :examples $ []
          :schema $ quote $ Fn calcit-theme.types/StoreData calcit-theme.schema/Op String Number (-> calcit-theme.types/StoreData)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns calcit-theme.updater
          :require $ respo.cursor :refer $ update-state-map
