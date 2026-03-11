let currentTurfId = null;

function GetParentResourceName() {
    return window.location.hostname === 'nui-game' ? 'mk-familysturfys' : 'mk-familysturfys';
}

function hideScoreboard() {
    const scoreboard = document.getElementById('scoreboard');
    scoreboard.classList.add('hidden');
}

function showScoreboard(data) {
    const scoreboard = document.getElementById('scoreboard');
    
    if (data.timer) {
        document.querySelector('.timer').textContent = data.timer;
    }
    if (data.attackerLogo) {
        const tigerLogo = document.querySelector('.tiger-logo');
        if (tigerLogo) {
            tigerLogo.style.backgroundImage = `url(${data.attackerLogo})`;
            tigerLogo.style.backgroundSize = 'cover';
        }
    }
    if (data.defenderLogo) {
        const mysticalLogo = document.querySelector('.mystical-logo');
        if (mysticalLogo) {
            mysticalLogo.style.backgroundImage = `url(${data.defenderLogo})`;
            mysticalLogo.style.backgroundSize = 'cover';
        }
    }
    
    if (data.attackerColor) {
        const attackIcon = document.querySelector('.attack-icon i');
        if (attackIcon) {
            attackIcon.style.color = data.attackerColor;
        }
    }
    
    if (data.defenderColor) {
        const defendIcon = document.querySelector('.defend-icon i');
        if (defendIcon) {
            defendIcon.style.color = data.defenderColor;
        }
    } else {
        const defendIcon = document.querySelector('.defend-icon i');
        if (defendIcon) {
            defendIcon.style.color = '#00FF00';
        }
    }
    
    document.getElementById('attackerScore').textContent = '0';
    document.getElementById('defenderScore').textContent = '0';
    
    scoreboard.classList.remove('hidden');
}

function updateScoreboard(data) {
    if (data.timer) {
        document.querySelector('.timer').textContent = data.timer;
    }
    if (data.attackerCount !== undefined) {
        document.getElementById('attackerScore').textContent = data.attackerCount;
    }
    if (data.defenderCount !== undefined) {
        document.getElementById('defenderScore').textContent = data.defenderCount;
    }
}

function showKillFeed() {
    const killFeed = document.getElementById('killFeed');
    killFeed.classList.remove('hidden');
}

function hideKillFeed() {
    const killFeed = document.getElementById('killFeed');
    killFeed.classList.add('hidden');
    killFeed.innerHTML = '';
}

function addKillFeed(data) {
    const killFeed = document.getElementById('killFeed');
    killFeed.classList.remove('hidden');
    
    const killItem = document.createElement('div');
    killItem.className = 'kill-item';
    
    const weaponIcon = getWeaponIcon(data.weapon);
    const killerTeamIcon = data.killerTeam === 'attacker' ? 'fas fa-gun attacker-icon' : 'fas fa-shield-halved defender-icon';
    const victimTeamIcon = data.victimTeam === 'attacker' ? 'fas fa-gun attacker-icon' : 'fas fa-shield-halved defender-icon';
    
    killItem.innerHTML = `
        <i class="kill-icon fas fa-times"></i>
        <span class="killer-name">${data.killerName}</span>
        <i class="weapon-icon ${weaponIcon}"></i>
        <span class="victim-name">${data.victimName}</span>
        <i class="team-icon ${victimTeamIcon}"></i>
    `;
    
    killFeed.appendChild(killItem);
    
    setTimeout(() => {
        if (killItem.parentNode) {
            killItem.remove();
        }
    }, 5000);
    
    if (killFeed.children.length > 5) {
        killFeed.removeChild(killFeed.firstChild);
    }
}

function getWeaponIcon(weapon) {
    switch(weapon) {
        case 'Revolver':
            return 'fas fa-gun';
        case 'Carbine':
            return 'fas fa-gun';
        case 'weapon_revolver':
            return 'fas fa-gun';
        case 'weapon_carbinerifle':
            return 'fas fa-gun';
        case 'weapon_assaultrifle':
            return 'fas fa-gun';
        default:
            return 'fas fa-fist-raised';
    }
}

document.addEventListener('DOMContentLoaded', function() {
    window.addEventListener('message', function(event) {
        const data = event.data;
        
        if (data.type === 'showScoreboard') {
            showScoreboard(data);
        } else if (data.type === 'hideScoreboard') {
            hideScoreboard();
        } else if (data.type === 'updateScoreboard') {
            updateScoreboard(data);
        } else if (data.type === 'showTurfUI') {
            showTurfUI(data);
        } else if (data.type === 'hideTurfUI') {
            hideTurfUI();
        } else if (data.type === 'updateTimer') {
            document.getElementById('timeLeft').textContent = data.timeLeft;
        } else if (data.type === 'showTurfTablet') {
            showTurfTablet(data);
        } else if (data.type === 'showFamilyRankings') {
            showFamilyRankings(data);
        } else if (data.type === 'showJuiceShop') {
            showJuiceShop();
        } else if (data.type === 'addKillFeed') {
            addKillFeed(data);
        } else if (data.type === 'showKillFeed') {
            showKillFeed();
        } else if (data.type === 'hideKillFeed') {
            hideKillFeed();
        }
    });
});

function showTurfUI(data) {
    currentTurfId = data.id;
    document.getElementById('turfOwner').textContent = data.owner;
    document.getElementById('defendsLeft').textContent = data.defendsLeft;
    document.getElementById('attacksLeft').textContent = data.attacksLeft;
    document.getElementById('timeLeft').textContent = data.timeLeft;
   
    const attackBtn = document.getElementById('attackBtn');
    if (data.canAttack === false) {
        attackBtn.disabled = true;
        attackBtn.textContent = 'Cannot Attack Own Turf';
        attackBtn.style.background = '#666666';
        attackBtn.style.cursor = 'not-allowed';
    } else {
        attackBtn.disabled = false;
        attackBtn.textContent = 'Start Attack';
        attackBtn.style.background = '#6170e7';
        attackBtn.style.cursor = 'pointer';
    }
    
    setupOptionButtons();
    
    document.getElementById('turfUI').classList.remove('hidden');
    
    setInterval(function() {
        fetch(`https://${GetParentResourceName()}/updateTimer`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({})
        });
    }, 60000);
}

function setupOptionButtons() {
    const weaponButtons = document.querySelectorAll('#weaponButtons .option-btn');
    const teamSizeButtons = document.querySelectorAll('#teamSizeButtons .option-btn');
    
    weaponButtons.forEach(btn => {
        btn.addEventListener('click', function() {
            const activeWeapons = document.querySelectorAll('#weaponButtons .option-btn.active');
            if (this.classList.contains('active')) {
                if (activeWeapons.length > 1) {
                    this.classList.remove('active');
                }
            } else {
                if (activeWeapons.length < 2) {
                    this.classList.add('active');
                }
            }
        });
    });
    
    teamSizeButtons.forEach(btn => {
        btn.addEventListener('click', function() {
            teamSizeButtons.forEach(b => b.classList.remove('active'));
            this.classList.add('active');
        });
    });
}

function hideTurfUI() {
    document.getElementById('turfUI').classList.add('hidden');
    currentTurfId = null;
}

function closeTurfUI() {
    hideTurfUI();
    fetch(`https://${GetParentResourceName()}/closeTurfUI`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({})
    });
}

function startAttack() {
    const activeWeapons = document.querySelectorAll('#weaponButtons .option-btn.active');
    const teamSizeBtn = document.querySelector('#teamSizeButtons .option-btn.active');
    
    const weapons = Array.from(activeWeapons).map(btn => btn.getAttribute('data-value'));
    const teamSize = teamSizeBtn ? parseInt(teamSizeBtn.getAttribute('data-value')) : 1;
    
    fetch(`https://${GetParentResourceName()}/startAttack`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            turfId: currentTurfId,
            weapons: weapons,
            teamSize: teamSize
        })
    });
    
    hideTurfUI();
}

function showTurfTablet(data) {
    const tablet = document.getElementById('turfTablet');
    const grid = document.getElementById('turfGrid');
    const tabletTitle = document.querySelector('.tablet-title h2');
    
    tabletTitle.innerHTML = `
        Turf Control System
        <span class="header-stats">
            <i class="fas fa-crosshairs"></i>
            Family Attacks Left: ${data.familyAttacksLeft}
        </span>
    `;
    
    grid.innerHTML = '';
    
    data.turfs.forEach(turf => {
        const card = document.createElement('div');
        card.className = 'turf-card';
        card.style.setProperty('--owner-color', turf.ownerColor);
        
        const statusClass = turf.contested ? 'status-contested' : 
                           turf.owner === 'Uncontrolled' ? 'status-uncontrolled' : 'status-controlled';
        const statusText = turf.contested ? 'Contested' : 
                          turf.owner === 'Uncontrolled' ? 'Uncontrolled' : 'Controlled';
        
        card.innerHTML = `
            <div class="turf-card-header">
                <h3 class="turf-name">${turf.name}</h3>
                <span class="turf-status ${statusClass}">${statusText}</span>
            </div>
            <div class="turf-owner">
                <div class="owner-icon"></div>
                <span class="owner-name">${turf.owner}</span>
            </div>
            <div class="turf-info">
                <div class="info-stat">
                    <div class="stat-label">Defends Left</div>
                    <div class="stat-value">${turf.defendsLeft}</div>
                </div>
                <div class="info-stat">
                    <div class="stat-label">Status</div>
                    <div class="stat-value">${turf.contested ? 'WAR' : 'PEACE'}</div>
                </div>
            </div>
            <div class="turf-actions">
                <button class="waypoint-btn" onclick="setWaypoint(${turf.id})">
                    <i class="fas fa-map-marker-alt"></i>
                    Set Waypoint
                </button>
            </div>
        `;
        
        grid.appendChild(card);
    });
    
    tablet.classList.remove('hidden');
}

function closeTurfTablet() {
    const tablet = document.getElementById('turfTablet');
    tablet.classList.add('hidden');
    
    fetch(`https://${GetParentResourceName()}/closeTurfTablet`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({})
    });
}

function showJuiceShop() {
    document.getElementById('juiceShop').classList.remove('hidden');
}

function closeJuiceShop() {
    document.getElementById('juiceShop').classList.add('hidden');
    fetch(`https://${GetParentResourceName()}/closeJuiceShop`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({})
    });
}

function buyItem(item, price) {
    fetch(`https://${GetParentResourceName()}/buyItem`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            item: item,
            price: price
        })
    });
}

function setWaypoint(turfId) {
    fetch(`https://${GetParentResourceName()}/setWaypoint`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({
            turfId: turfId
        })
    });
}

function showFamilyRankings(data) {
    console.log('Received family rankings data:', data);
    
    const rankings = document.getElementById('familyRankings');
    const tableBody = document.getElementById('rankingsTableBody');
    const awardBtn = document.getElementById('awardBtn');
    
    tableBody.innerHTML = '';
    
    let families = [];
    if (data && data.families && Array.isArray(data.families)) {
        families = data.families.slice(0, 10);
    } else if (Array.isArray(data)) {
        families = data.slice(0, 10);
    }
    
    console.log('Processing families:', families);
    
    if (families.length === 0) {
        const row = document.createElement('div');
        row.className = 'table-row';
        row.innerHTML = `
            <div class="rank-number">-</div>
            <div class="family-name-cell">No families found</div>
            <div class="owner-name-cell">-</div>
            <div class="stat-cell">-</div>
            <div class="stat-cell">-</div>
        `;
        tableBody.appendChild(row);
    } else {
        families.forEach((family, index) => {
            console.log(`Creating row for family ${index + 1}:`, family);
            
            const row = document.createElement('div');
            row.className = 'table-row';
            
            row.innerHTML = `
                <div class="rank-number">${index + 1}</div>
                <div class="family-name-cell">${family.name || 'Unknown Family'}</div>
                <div class="owner-name-cell">${family.ownerName || 'Unknown'}</div>
                <div class="stat-cell">${family.members || 0}</div>
                <div class="stat-cell">${family.zones || 0}</div>
            `;
            
            tableBody.appendChild(row);
        });
    }
    
    if (data && data.canClaim !== undefined) {
        if (data.canClaim) {
            awardBtn.disabled = false;
            awardBtn.textContent = 'TAKE THE AWARD';
            awardBtn.style.background = '#6170e7';
            awardBtn.style.cursor = 'pointer';
        } else {
            awardBtn.disabled = true;
            awardBtn.textContent = 'CLAIMED';
            awardBtn.style.background = '#666666';
            awardBtn.style.cursor = 'not-allowed';
        }
    } else {
        awardBtn.disabled = true;
        awardBtn.textContent = 'NOT ELIGIBLE';
        awardBtn.style.background = '#666666';
        awardBtn.style.cursor = 'not-allowed';
    }
    
    rankings.classList.remove('hidden');
}

function closeFamilyRankings() {
    const rankings = document.getElementById('familyRankings');
    rankings.classList.add('hidden');
    
    fetch(`https://${GetParentResourceName()}/closeFamilyRankings`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({})
    });
}

function claimAward() {
    fetch(`https://${GetParentResourceName()}/claimAward`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify({})
    }).then(() => {
        closeFamilyRankings();
    });
}

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        const rankings = document.getElementById('familyRankings');
        if (!rankings.classList.contains('hidden')) {
            closeFamilyRankings();
        }
    }
});