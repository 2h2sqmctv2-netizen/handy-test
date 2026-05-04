// NUI Script for FiveM Phone

let phoneNumber = null;

// Listen for messages from client
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.action === 'openPhone') {
        phoneNumber = data.phoneNumber;
        document.getElementById('phone').style.display = 'block';
        updateTime();
    } else if (data.action === 'closePhone') {
        document.getElementById('phone').style.display = 'none';
    }
});

// Close phone
function closePhone() {
    fetch('https://phone/closePhone', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    });
}

// Update time
function updateTime() {
    const now = new Date();
    const time = now.toLocaleTimeString('en-US', { hour12: false });
    document.getElementById('time').textContent = time;
    setTimeout(updateTime, 1000);
}

// App clicks (placeholders)
document.querySelectorAll('.app').forEach(app => {
    app.addEventListener('click', function() {
        const appName = this.dataset.app;
        console.log('Opened app:', appName);
        // Implement app opening logic here
    });
});