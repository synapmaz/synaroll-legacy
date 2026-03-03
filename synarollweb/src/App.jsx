import './App.css';
import {Routes, Route} from 'react-router-dom';
import Home from './Home/Home.jsx';
import Header from './Header/Header.jsx';
import Roll from './Roll/roll.jsx';
// import Error from './Error.js';

function App() {
  return (
    <div className="app"> 
      <header>{<Header/>}</header>
      <Routes>
        <Route path="/roll" element={<Roll/>} />
        <Route path="/home" element={<Home/>} />
        {/* <Route path="*" element={<Error/>} /> */}
      </Routes>
    </div>
  ); 
}

export default App;
