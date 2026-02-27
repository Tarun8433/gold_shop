import React, { useEffect, useRef } from 'react'
import './services.css'
import {BiCheck} from 'react-icons/bi'

const Services = () => {
  const scrollRef = useRef(null);
  const [activeSlide, setActiveSlide] = React.useState(0);
  const totalSlides = 2; // 4 cards / 2 per view = 2 slides

  useEffect(() => {
    const scrollContainer = scrollRef.current;
    if (!scrollContainer) return;

    let scrollInterval;
    let isPaused = false;

    const updateActiveSlide = () => {
      const containerWidth = scrollContainer.clientWidth;
      const currentScroll = scrollContainer.scrollLeft;
      const slideIndex = Math.round(currentScroll / containerWidth);
      setActiveSlide(slideIndex);
    };

    const startAutoScroll = () => {
      scrollInterval = setInterval(() => {
        if (!isPaused && scrollContainer) {
          const containerWidth = scrollContainer.clientWidth;
          const scrollAmount = containerWidth; // Scroll by container width to show next 2 cards
          const maxScroll = scrollContainer.scrollWidth - scrollContainer.clientWidth;
          const nextScroll = scrollContainer.scrollLeft + scrollAmount;

          if (nextScroll >= maxScroll) {
            scrollContainer.scrollTo({ left: 0, behavior: 'smooth' });
          } else {
            scrollContainer.scrollTo({ left: nextScroll, behavior: 'smooth' });
          }
          setTimeout(updateActiveSlide, 500);
        }
      }, 4000);
    };

    const handleMouseEnter = () => { isPaused = true; };
    const handleMouseLeave = () => { isPaused = false; };

    scrollContainer.addEventListener('mouseenter', handleMouseEnter);
    scrollContainer.addEventListener('mouseleave', handleMouseLeave);
    scrollContainer.addEventListener('scroll', updateActiveSlide);

    startAutoScroll();

    return () => {
      clearInterval(scrollInterval);
      scrollContainer.removeEventListener('mouseenter', handleMouseEnter);
      scrollContainer.removeEventListener('mouseleave', handleMouseLeave);
      scrollContainer.removeEventListener('scroll', updateActiveSlide);
    };
  }, []);

  return (
    <section id="services">
      <h5>What I Know</h5>
      <h2>Skills</h2>

      <div className="container services__container" ref={scrollRef}>
        <article className='service'>
          <div className="service__head">
            <h3>Flutter Development</h3>
          </div>

          <ul className="service__list">
            <li>
              <BiCheck className='service__list-icon'/>
              <p>Flutter Framework (Material Design)</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Dart Programming</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Cross-Platform Mobile Apps</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Android & iOS Development</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>RESTful API Integration</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>SOAP API Integration</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Mobile UI/UX Implementation</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>App Store Deployment</p>
            </li>
          </ul>
        </article>

        <article className='service'>
          <div className="service__head">
            <h3>State Management</h3>
          </div>

          <ul className="service__list">
            <li>
              <BiCheck className='service__list-icon'/>
              <p>GetX (Mostly Used)</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Provider</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Bloc Pattern</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>State Management Architecture</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Dependency Injection</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>App Architecture Patterns</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Performance Optimization</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Testing & Debugging</p>
            </li>
          </ul>
        </article>

        <article className='service'>
          <div className="service__head">
            <h3>Database & Backend</h3>
          </div>

          <ul className="service__list">
            <li>
              <BiCheck className='service__list-icon'/>
              <p>Firebase</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Hive DB</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>SQLite</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>MongoDB</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>ObjectBox (Exploring)</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Node.js (Exploring)</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>JavaScript</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Java</p>
            </li>
          </ul>
        </article>

        <article className='service'>
          <div className="service__head">
            <h3>Design & Tools</h3>
          </div>

          <ul className="service__list">
            <li>
              <BiCheck className='service__list-icon'/>
              <p>Adobe XD</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>UI/UX Design</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Material Design</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Version Control (Git)</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Wireframing & Prototyping</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>App Architecture Design</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Agile Development</p>
            </li>

            <li>
              <BiCheck className='service__list-icon'/>
              <p>Team Collaboration</p>
            </li>
          </ul>
        </article>

      </div>

      <div className="slide-indicators">
        {[...Array(totalSlides)].map((_, index) => (
          <span
            key={index}
            className={`indicator ${activeSlide === index ? 'active' : ''}`}
          ></span>
        ))}
      </div>
    </section>
  )
}

export default Services