        document.addEventListener('scroll', () => {
            const header = document.querySelector('header');
            if (window.scrollY > 50) {
                header.classList.add('shadow-sm');
                header.style.backgroundColor = 'rgba(251, 249, 248, 0.95)';
                header.style.backdropFilter = 'blur(10px)';
            } else {
                header.classList.remove('shadow-sm');
                header.style.backgroundColor = '#fbf9f8';
                header.style.backdropFilter = 'none';
            }
        });