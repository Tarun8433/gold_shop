import React from 'react'
import './themetoggle.css'
import { MdLightMode, MdDarkMode } from 'react-icons/md'

const ThemeToggle = ({ theme, toggleTheme }) => {
  return (
    <div className="theme-toggle" onClick={toggleTheme}>
      {theme === 'light' ? <MdDarkMode /> : <MdLightMode />}
    </div>
  )
}

export default ThemeToggle
