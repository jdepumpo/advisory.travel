// Dependencies
import { RalixApp } from 'ralix'
import "@hotwired/turbo-rails"

// Controllers
import AppCtrl      from './controllers/app'
import CountriesCtrl from './controllers/countries'

// Components
import RemoteModal  from './components/remote_modal'
import Tooltip      from './components/tooltip'
import Protomap     from './components/protomap'
import CountrySearch from './components/country_search'

const App = new RalixApp({
  routes: {
    '/countries$': CountriesCtrl,
    '/.*': AppCtrl
  },
  components: [
    RemoteModal,
    Tooltip,
    Protomap,
    CountrySearch,
  ]
})

App.start()
