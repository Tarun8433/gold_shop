import React from 'react'
import './downloadcv.css'
import { HiDownload } from 'react-icons/hi'
import CV from '../../assets/cv.pdf'

const DownloadCV = () => {
  return (
    <a href={CV} download="Tarun_Kumar_Sahani_CV.pdf" className="download-cv-btn" title="Download CV">
      <HiDownload />
      <span>Download CV</span>
    </a>
  )
}

export default DownloadCV
