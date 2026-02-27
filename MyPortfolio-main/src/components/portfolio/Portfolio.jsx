import React, { useEffect, useRef } from 'react'
import './portfolio.css'
import BBITTOKEN from '../../assets/bbittoken.png'
import ARTHOUSE from '../../assets/influe.png'
import INFLUE from '../../assets/astromygalaxy.png'
import ASTROMYGALAXY from '../../assets/arthouse.png'
import ASTROLOGER from '../../assets/astrologer.png'
import KEEVASTU from '../../assets/keevastu.png'
import MOTIV8 from '../../assets/motiv8.png'

const Portfolio = () => {
  const scrollRef = useRef(null);
  const [activeSlide, setActiveSlide] = React.useState(0);
  const totalSlides = 8; // 8 portfolio items

  useEffect(() => {
    const scrollContainer = scrollRef.current;
    if (!scrollContainer) return;

    let scrollInterval;
    let isPaused = false;
    let currentIndex = 0;

    const updateActiveSlide = () => {
      const cardWidth = 350 + 32; // card width + gap
      const currentScroll = scrollContainer.scrollLeft;
      const slideIndex = Math.round(currentScroll / cardWidth);
      setActiveSlide(slideIndex);
    };

    const startAutoScroll = () => {
      scrollInterval = setInterval(() => {
        if (!isPaused && scrollContainer) {
          const cardWidth = 350 + 32; // card width + gap
          const maxScroll = scrollContainer.scrollWidth - scrollContainer.clientWidth;
          const nextScroll = (currentIndex + 1) * cardWidth;

          if (nextScroll >= maxScroll) {
            currentIndex = 0;
            scrollContainer.scrollTo({ left: 0, behavior: 'smooth' });
          } else {
            currentIndex++;
            scrollContainer.scrollTo({ left: nextScroll, behavior: 'smooth' });
          }
          setTimeout(updateActiveSlide, 500);
        }
      }, 1500);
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
    <section id="portfolio">
      <h5>My Recent Work</h5>
      <h2>Portfolio</h2>

      <div className="container port__cont" ref={scrollRef}>
        <article className='port__item'>

          <div className="port__item-img">
            <img src={BBITTOKEN} alt="BitToken MLM App" />
          </div>

          <h3>BBit Token (MLM App)</h3>
          <p className="port__item-desc">BBit Token is a cryptocurrency designed to facilitate secure and efficient transactions within its ecosystem. It operates on blockchain technology, which ensures transparency and decentralization. BBit Token aims to provide a decentralized financial system, enabling users to send and receive payments, invest, and participate in various decentralized applications (DApps) within its network.</p>
          <div className="port__item-cta">
            <a href="https://github.com/Tarun8433" className='btn' target='_blank'>Github</a>
            <a href="https://play.google.com/store/apps/details?id=com.b.bbittoken" className='btn btn-primary' target='_blank'>Play Store</a>
          </div>

        </article>

        <article className='port__item'>

          <div className="port__item-img">
            <img src={ARTHOUSE} alt="Art House" />
          </div>

          <h3>Art House (Event Explorer)</h3>
          <p className="port__item-desc">Art House is a platform for artists and art lovers to connect, showcase, and trade creativity. Whether you're an artist looking to sell paintings, track leads, or organize events, or a user looking to explore and purchase unique artwork, this app has everything you need!</p>
          <div className="port__item-cta">
            <a href="https://github.com/Tarun8433" className='btn' target='_blank'>Github</a>
            <a href="https://play.google.com/store/apps/details?id=com.sign.arthouse" className='btn btn-primary' target='_blank'>Play Store</a>
          </div>

        </article>

        <article className='port__item'>

          <div className="port__item-img">
            <img src={INFLUE} alt="Influe App" />
          </div>

          <h3>Influe - Influencer Platform</h3>
          <p className="port__item-desc">Influe is a platform that connects influencers and brands directly for seamless collaborations — without any middlemen. Our app makes it easy for influencers to discover brand deals and for brands to connect with creators who align with their target audience.</p>
          <div className="port__item-cta">
            <a href="https://github.com/Tarun8433" className='btn' target='_blank'>Github</a>
            <a href="https://play.google.com/store/apps/details?id=com.sig.influe" className='btn btn-primary' target='_blank'>Play Store</a>
          </div>

        </article>

        <article className='port__item'>

          <div className="port__item-img">
            <img src={ASTROMYGALAXY} alt="Astro My Galaxy" />
          </div>

          <h3>Astro My Galaxy: Astrology App</h3>
          <p className="port__item-desc">Astro My Galaxy – Plant Solutions Now!
Trusted app for online horoscopes, astrological consultations, and plant-based problem solving.</p>
          <div className="port__item-cta">
            <a href="https://github.com/Tarun8433" className='btn' target='_blank'>Github</a>
            <a href="https://play.google.com/store/apps/details?id=com.galaxy.astromygalaxy" className='btn btn-primary' target='_blank'>Play Store</a>
          </div>
        </article>

        <article className='port__item'>

          <div className="port__item-img">
            <img src={ASTROLOGER} alt="Astrologer App" />
          </div>

          <h3>Astrologer App Astro My Galaxy</h3>
          <p className="port__item-desc">Professional astrologer platform to manage clients, provide consultations, and handle appointments with integrated payment system.</p>
          <div className="port__item-cta">
            <a href="https://github.com/Tarun8433" className='btn' target='_blank'>Github</a>
            <a href="https://play.google.com/store/apps/details?id=com.astromygalaxy.provider" className='btn btn-primary' target='_blank'>Play Store</a>
          </div>

        </article>

        <article className='port__item'>

          <div className="port__item-img">
            <img src={KEEVASTU} alt="Keevastu Interior" />
          </div>

          <h3>Keevastu Interior</h3>
          <p className="port__item-desc">Keevastu is a leading interior service provider, delivering elegant and functional design solutions for homes, offices, and commercial spaces.</p>
          <div className="port__item-cta">
            <a href="https://github.com/Tarun8433" className='btn' target='_blank'>Github</a>
            <a href="https://play.google.com/store/apps/details?id=com.keevastu.interior" className='btn btn-primary' target='_blank'>Play Store</a>
          </div>

        </article>

        <article className='port__item'>

          <div className="port__item-img">
            <img src={MOTIV8} alt="Motiv8" />
          </div>

          <h3>Motiv8</h3>
          <p className="port__item-desc">Motiv8 offers a smooth and reliable shopping experience from start to finish. Browse thousands of products across fashion, electronics, home essentials, beauty, and more—all organized in clear categories with powerful search and filters.</p>
          <div className="port__item-cta">
            <a href="https://github.com/Tarun8433" className='btn' target='_blank'>Github</a>
            <a href="https://play.google.com/store/apps/details?id=com.sign.motiv8" className='btn btn-primary' target='_blank'>Play Store</a>
          </div>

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

export default Portfolio