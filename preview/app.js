// ========================================================
// FIREBASE AUTHENTICATION CONFIGURATION
// To enable real SMS verification, replace these values with your Firebase Project config.
// ========================================================
const firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "YOUR_AUTH_DOMAIN",
    projectId: "YOUR_PROJECT_ID",
    storageBucket: "YOUR_STORAGE_BUCKET",
    messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
    appId: "YOUR_APP_ID"
};

const isRealFirebaseEnabled = firebaseConfig.apiKey !== "YOUR_API_KEY" && firebaseConfig.apiKey !== "";

if (isRealFirebaseEnabled) {
    try {
        firebase.initializeApp(firebaseConfig);
    } catch (e) {
        console.error("Firebase Initialization Error:", e);
    }
}

// ========================================================
// FITLIFE PREMIUM SIMULATOR CENTRAL STATE (V4 3D AI SPECIAL)
// ========================================================

const state = {
    selectedNavIndex: 0,
    
    profile: {
        name: 'Alex Johnson',
        email: 'alex@example.com',
        dailyWaterGoalMl: 3000,
        dailyCalorieGoal: 2000,
        dailyStepGoal: 10000,
        streakDays: 5,
        achievements: ['First Workout', 'Hydration Hero', 'Step Master'],
        remindersEnabled: true,
        darkMode: true,
        xp: 150,
        reminderWaterHours: 2,
        reminderWorkoutTime: '08:00'
    },

    today: {
        steps: 7245,
        caloriesBurned: 680,
        workoutDuration: 45,
        waterIntakeMl: 2100,
        sleepHours: 7.5,
        mood: 'Good'
    },

    workouts: [
        {
            id: 'w1',
            name: 'Morning Run',
            durationMinutes: 45,
            caloriesBurned: 450,
            category: 'Running',
            date: '2026-05-28'
        },
        {
            id: 'w2',
            name: 'Evening Yoga',
            durationMinutes: 30,
            caloriesBurned: 150,
            category: 'Yoga',
            date: '2026-05-27'
        },
        {
            id: 'w3',
            name: 'Power Gym Session',
            durationMinutes: 60,
            caloriesBurned: 520,
            category: 'Gym',
            date: '2026-05-26'
        },
        {
            id: 'w4',
            name: 'Outdoor Cycling',
            durationMinutes: 50,
            caloriesBurned: 380,
            category: 'Cycling',
            date: '2026-05-20'
        }
    ],

    waterLogs: [
        { time: '08:00 AM', amountMl: 250 },
        { time: '11:00 AM', amountMl: 500 },
        { time: '02:00 PM', amountMl: 250 },
        { time: '05:00 PM', amountMl: 600 },
        { time: '07:30 PM', amountMl: 500 }
    ],

    bodyStats: [
        { date: '28 May 2026', weight: '72.5 kg', fat: '18.5%', muscle: '56.3 kg' },
        { date: '20 May 2026', weight: '72.8 kg', fat: '18.7%', muscle: '56.1 kg' },
        { date: '15 May 2026', weight: '73.2 kg', fat: '19.0%', muscle: '55.8 kg' }
    ]
};

// Calendar month indexing variables
let progCalMonthIdx = 4; // May 2026
let progCalYearVal = 2026;

// ========================================================
// 1. INITIALIZATION & BOOTSTRAP
// ========================================================

document.addEventListener('DOMContentLoaded', () => {
    updateClock();
    setInterval(updateClock, 60000);

    // Initial Splash Screen loading progress
    let progress = 0;
    const progressInterval = setInterval(() => {
        progress += 4;
        const splashProgress = document.getElementById('splash-progress');
        if (splashProgress) {
            splashProgress.style.width = progress + '%';
        }
        if (progress >= 100) {
            clearInterval(progressInterval);
            transitionScreen('screen-splash', 'screen-onboarding');
        }
    }, 60);

    // Bind current date on Dashboard
    const options = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
    const dashDateText = document.getElementById('dash-date-text');
    if (dashDateText) {
        dashDateText.textContent = new Date().toLocaleDateString('en-US', options);
    }

    setupEventListeners();
    
    // Load initial stored workouts, water logs, body stats, and today's metrics
    const savedWorkouts = localStorage.getItem('fitlife_workouts');
    if (savedWorkouts) {
        state.workouts = JSON.parse(savedWorkouts);
    }
    const savedWaterLogs = localStorage.getItem('fitlife_water_logs');
    if (savedWaterLogs) {
        state.waterLogs = JSON.parse(savedWaterLogs);
    }
    const savedBodyStats = localStorage.getItem('fitlife_body_stats');
    if (savedBodyStats) {
        state.bodyStats = JSON.parse(savedBodyStats);
    }
    const savedTodayStats = localStorage.getItem('fitlife_today_stats');
    if (savedTodayStats) {
        state.today = JSON.parse(savedTodayStats);
    }

    // Load initial stored name
    const savedName = localStorage.getItem('fitlife_profile_name');
    if (savedName) {
        state.profile.name = savedName;
    }
    syncProfileNameUI();

    // Load initial stored avatar
    const savedAvatar = localStorage.getItem('fitlife_avatar');
    if (savedAvatar) {
        syncAvatarUI(savedAvatar);
    }

    renderWorkoutsList();
    renderWaterLogsList();
    renderBodyStatsHistory();
    updateDashboardUI();
    generateCalendarDays(4, 2026); // May 2026
    generateProgCalendarDays(4, 2026); // Progress Screen Calendar
});

function syncProfileNameUI() {
    const nameText = document.getElementById('profile-name-text');
    const nameInput = document.getElementById('input-profile-name');
    if (nameText) nameText.textContent = state.profile.name;
    if (nameInput) nameInput.value = state.profile.name;

    const greetingText = document.querySelector('.greeting');
    if (greetingText) {
        let prefix = "Good Morning";
        const hr = new Date().getHours();
        if (hr >= 12 && hr < 17) prefix = "Good Afternoon";
        else if (hr >= 17) prefix = "Good Evening";
        greetingText.innerHTML = `${prefix}, ${state.profile.name.split(' ')[0]}! 👋`;
    }

    const shareNameText = document.getElementById('share-name-text');
    if (shareNameText) shareNameText.textContent = state.profile.name;
}

function saveStateToLocalStorage() {
    localStorage.setItem('fitlife_workouts', JSON.stringify(state.workouts));
    localStorage.setItem('fitlife_water_logs', JSON.stringify(state.waterLogs));
    localStorage.setItem('fitlife_body_stats', JSON.stringify(state.bodyStats));
    localStorage.setItem('fitlife_today_stats', JSON.stringify(state.today));
}

function syncAvatarUI(base64Data) {
    const imgProfile = document.getElementById('img-avatar-profile');
    const imgShare = document.getElementById('img-avatar-share');
    
    if (imgProfile) {
        imgProfile.src = base64Data;
        imgProfile.style.display = 'block';
        imgProfile.classList.remove('hidden');
    }
    
    if (imgShare) {
        imgShare.src = base64Data;
        imgShare.style.display = 'block';
        imgShare.classList.remove('hidden');
    }
}

let notchTimeout;
function showNotchNotification(text) {
    const banner = document.getElementById('notification-banner-push');
    const bannerText = document.getElementById('notification-banner-text');
    
    if (banner && bannerText) {
        bannerText.textContent = text;
        banner.classList.remove('hidden');
        
        clearTimeout(notchTimeout);
        notchTimeout = setTimeout(() => {
            banner.classList.add('hidden');
        }, 4000);
    }
}

function updateClock() {
    const now = new Date();
    let hours = now.getHours();
    let minutes = now.getMinutes();
    const ampm = hours >= 12 ? 'PM' : 'AM';
    hours = hours % 12;
    hours = hours ? hours : 12;
    minutes = minutes < 10 ? '0' + minutes : minutes;
    const statusTime = document.getElementById('status-time');
    if (statusTime) {
        statusTime.textContent = hours + ':' + minutes + ' ' + ampm;
    }
}

function transitionScreen(fromId, toId) {
    const fromScreen = document.getElementById(fromId);
    const toScreen = document.getElementById(toId);
    if (fromScreen) fromScreen.classList.remove('active');
    if (toScreen) toScreen.classList.add('active');

    const bottomNavbar = document.getElementById('phone-bottom-navbar');
    if (bottomNavbar) {
        const dashboardScreens = ['screen-home', 'screen-workouts', 'screen-analytics', 'screen-ai-smart', 'screen-profile'];
        if (dashboardScreens.includes(toId)) {
            bottomNavbar.classList.remove('hidden');
            const navIndexMap = {
                'screen-home': 0,
                'screen-workouts': 1,
                'screen-analytics': 2,
                'screen-ai-smart': 3,
                'screen-profile': 4
            };
            setActiveBottomTab(navIndexMap[toId]);
        } else {
            bottomNavbar.classList.add('hidden');
        }
    }
}

// ========================================================
// 2. RENDERING CONTROLLERS
// ========================================================

function updateDashboardUI() {
    const stepRatio = Math.min(state.today.steps / state.profile.dailyStepGoal, 1.0);
    const calRatio = Math.min(state.today.caloriesBurned / state.profile.dailyCalorieGoal, 1.0);
    const waterRatio = Math.min(state.today.waterIntakeMl / state.profile.dailyWaterGoalMl, 1.0);
    const overallRatio = (stepRatio + calRatio + waterRatio) / 3;

    const circleOffset = 251.2 - (251.2 * overallRatio);
    const dashCircleProgress = document.getElementById('dash-circle-progress');
    if (dashCircleProgress) {
        dashCircleProgress.style.strokeDashoffset = circleOffset;
    }
    const dashPercentageText = document.getElementById('dash-percentage-text');
    if (dashPercentageText) {
        dashPercentageText.textContent = Math.round(overallRatio * 100) + '%';
    }

    const txtCals = document.getElementById('text-calories-burned');
    if (txtCals) txtCals.textContent = `${state.today.caloriesBurned} / ${state.profile.dailyCalorieGoal} kcal`;

    const txtSteps = document.getElementById('text-steps');
    if (txtSteps) txtSteps.textContent = `${state.today.steps.toLocaleString()} / ${state.profile.dailyStepGoal.toLocaleString()}`;

    const txtDuration = document.getElementById('text-duration');
    if (txtDuration) txtDuration.textContent = `${state.today.workoutDuration} / 60 min`;

    const waterLiters = (state.today.waterIntakeMl / 1000).toFixed(1);
    const waterOffset = 276.3 - (276.3 * Math.min(state.today.waterIntakeMl / state.profile.dailyWaterGoalMl, 1.0));
    const waterProgressRing = document.getElementById('water-progress-ring');
    if (waterProgressRing) {
        waterProgressRing.style.strokeDashoffset = waterOffset;
    }
    const waterLitersText = document.getElementById('water-liters-text');
    if (waterLitersText) {
        waterLitersText.textContent = `${waterLiters} L`;
    }

    // Settings screen target updates
    const goalsStepsText = document.getElementById('profile-steps-goal-text');
    if (goalsStepsText) {
        goalsStepsText.textContent = `${(state.profile.dailyStepGoal / 1000).toFixed(0)}k steps ›`;
    }

    const textXPCount = document.getElementById('text-xp-count');
    if (textXPCount) {
        textXPCount.textContent = `+${state.profile.xp} XP`;
    }

    // Dynamic AI Suggestions update
    const aiSuggestionText = document.getElementById('ai-suggestion-text');
    if (aiSuggestionText) {
        if (state.today.steps < state.profile.dailyStepGoal) {
            const stepsLeft = state.profile.dailyStepGoal - state.today.steps;
            aiSuggestionText.innerHTML = `You are only **${stepsLeft.toLocaleString()} steps** away from your daily goal! Take a quick 10-minute walk to burn about **80 kcal** and reach your milestone.`;
        } else if (state.today.waterIntakeMl < state.profile.dailyWaterGoalMl) {
            const waterLeft = state.profile.dailyWaterGoalMl - state.today.waterIntakeMl;
            aiSuggestionText.innerHTML = `Hydration alert: You need **${waterLeft} ml** more water today to reach your target. Drinking water boosts focus and cellular energy by **20%**!`;
        } else {
            aiSuggestionText.innerHTML = `Outstanding work, Alex! All targets are reached today. Your recovery readiness is high. Ensure at least **7.5 hours of REM sleep** tonight to lock in muscle gains!`;
        }
    }
}

function renderWorkoutsList() {
    const listContainer = document.getElementById('list-workouts-history');
    if (!listContainer) return;
    listContainer.innerHTML = '';

    state.workouts.forEach((w) => {
        const card = document.createElement('div');
        card.className = 'glass-card workout-log-card';
        card.style.marginBottom = '12px';
        
        let emoji = '⭐';
        if (w.category === 'Running') emoji = '🏃';
        else if (w.category === 'Yoga') emoji = '🧘';
        else if (w.category === 'Gym') emoji = '🏋️';
        else if (w.category === 'Cycling') emoji = '🚴';

        const formattedDate = new Date(w.date).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });

        card.innerHTML = `
            <div class="w-left">
                <div class="w-avatar">${emoji}</div>
                <div class="w-details">
                    <span class="w-name">${w.name}</span>
                    <span class="w-info">${w.durationMinutes} min • ${w.caloriesBurned} kcal • ${formattedDate}</span>
                </div>
            </div>
            <span class="w-chevron">›</span>
        `;
        card.addEventListener('click', () => showWorkoutDetails(w));
        listContainer.appendChild(card);
    });
}

function renderWaterLogsList() {
    const listContainer = document.getElementById('list-water-logs');
    if (!listContainer) return;
    listContainer.innerHTML = '';

    if (state.waterLogs.length === 0) {
        listContainer.innerHTML = `<div style="text-align:center; padding:15px; color:rgba(255,255,255,0.25); font-size:12px;">No water logs today.</div>`;
        return;
    }

    state.waterLogs.forEach((wl) => {
        const item = document.createElement('div');
        item.className = 'w-log-item';
        item.innerHTML = `
            <span class="time">⌚ ${wl.time}</span>
            <span class="ml">+${wl.amountMl} ml</span>
        `;
        listContainer.appendChild(item);
    });
}

function renderBodyStatsHistory() {
    const listContainer = document.getElementById('list-stats-history');
    if (!listContainer) return;
    listContainer.innerHTML = '';

    state.bodyStats.forEach((s) => {
        const card = document.createElement('div');
        card.className = 'glass-card workout-log-card';
        card.style.marginBottom = '12px';
        card.innerHTML = `
            <div class="w-left">
                <div class="w-avatar" style="background:rgba(255,255,255,0.03);">📊</div>
                <div class="w-details">
                    <span class="w-name">${s.date}</span>
                    <span class="w-info">Fat: ${s.fat} • Muscle: ${s.muscle}</span>
                </div>
            </div>
            <span class="bold" style="color:var(--neon-purple); font-size:14px;">${s.weight}</span>
        `;
        listContainer.appendChild(card);
    });
}

function showWorkoutDetails(workout) {
    const detailsScreenBody = document.getElementById('workout-details-body');
    if (!detailsScreenBody) return;
    document.getElementById('workout-details-title').textContent = workout.name;

    let emoji = '⭐';
    if (workout.category === 'Running') emoji = '🏃';
    else if (workout.category === 'Yoga') emoji = '🧘';
    else if (workout.category === 'Gym') emoji = '🏋️';
    else if (workout.category === 'Cycling') emoji = '🚴';

    const formattedDate = new Date(workout.date).toLocaleDateString('en-US', { month: 'long', day: 'numeric', year: 'numeric' });

    detailsScreenBody.innerHTML = `
        <div class="glass-card glow-shadow" style="display:flex; align-items:center; gap:20px; margin-bottom:20px;">
            <div class="w-avatar" style="width:54px; height:54px; font-size:22px;">${emoji}</div>
            <div>
                <span class="bold" style="color:var(--neon-purple); font-size:12px;">${workout.category}</span>
                <p style="color:rgba(255,255,255,0.6); font-size:12px; margin-top:2px;">${formattedDate}</p>
            </div>
        </div>

        <div class="det-row-stats">
            <div class="glass-card det-stat-item">
                <span class="lbl">Duration</span>
                <span class="num">${workout.durationMinutes}</span>
                <span class="sub blue">min</span>
            </div>
            <div class="glass-card det-stat-item">
                <span class="lbl">Calories</span>
                <span class="num">${workout.caloriesBurned}</span>
                <span class="sub pink">kcal</span>
            </div>
            <div class="glass-card det-stat-item">
                <span class="lbl">Heart Rate</span>
                <span class="num">132</span>
                <span class="sub purple">bpm</span>
            </div>
        </div>

        <h4 class="section-title">Intensity Over Time</h4>
        <div class="glass-card chart-card-weight" style="margin-bottom:20px;">
            <div style="font-weight: bold; color: white; margin-bottom:6px;">132 bpm <span style="font-size:11px; font-weight:normal; color:rgba(255,255,255,0.3);">Average</span></div>
            <div class="sparkline-wrapper">
                <svg viewBox="0 0 200 60" class="sparkline-svg">
                    <path d="M0,45 Q30,15 60,35 T120,20 T180,42 L200,45" class="line-path pink" />
                </svg>
            </div>
        </div>

        <button class="btn-delete-workout" id="btn-delete-workout-action" style="background:rgba(255, 59, 48, 0.15); color:#ff3b30; border:1px solid rgba(255, 59, 48, 0.3); width:100%; padding:14px; border-radius:12px; font-weight:bold; cursor:pointer; transition:all 0.2s;">Delete Workout</button>
    `;

    document.getElementById('btn-delete-workout-action').addEventListener('click', () => {
        state.workouts = state.workouts.filter(w => w.id !== workout.id);
        renderWorkoutsList();
        generateCalendarDays(4, 2026);
        generateProgCalendarDays(progCalMonthIdx, progCalYearVal);
        transitionScreen('screen-workout-details', 'screen-workouts');
    });

    transitionScreen('screen-workouts', 'screen-workout-details');
}

// ========================================================
// 3. NAVIGATION TAB SWITCHERS
// ========================================================

function setActiveBottomTab(tabIndex) {
    const tabs = document.querySelectorAll('#phone-bottom-navbar .nav-tab');
    tabs.forEach(t => t.classList.remove('active'));
    if (tabs[tabIndex]) tabs[tabIndex].classList.add('active');
    state.selectedNavIndex = tabIndex;
}

function handleTabClick(index) {
    const activeScreen = document.querySelector('.screen.active');
    if (!activeScreen) return;

    const screenMapping = {
        0: 'screen-home',
        1: 'screen-workouts',
        2: 'screen-analytics',
        3: 'screen-ai-smart',
        4: 'screen-profile'
    };

    const targetId = screenMapping[index];
    if (activeScreen.id === targetId) return;

    setActiveBottomTab(index);
    transitionScreen(activeScreen.id, targetId);
}

// ========================================================
// 4. ACTION INTERACTORS & EVENT LISTENABLES
// ========================================================

function setupEventListeners() {
    // 3D Perspective Tilting Bezel
    const frame = document.querySelector('.smartphone-frame');
    const container = document.querySelector('.simulation-container');
    
    if (frame && container) {
        container.addEventListener('mousemove', (e) => {
            const rect = container.getBoundingClientRect();
            const x = e.clientX - rect.left - rect.width / 2;
            const y = e.clientY - rect.top - rect.height / 2;
            
            // Limit degrees to 10
            const xDeg = -(y / (rect.height / 2)) * 10;
            const yDeg = (x / (rect.width / 2)) * 10;
            
            frame.style.transform = `perspective(1200px) rotateX(${xDeg}deg) rotateY(${yDeg}deg) scale(1.02)`;
        });
        
        container.addEventListener('mouseleave', () => {
            frame.style.transform = 'perspective(1200px) rotateX(0deg) rotateY(0deg) scale(1)';
        });
    }

    // Bottom navigation
    const tabs = document.querySelectorAll('#phone-bottom-navbar .nav-tab');
    tabs.forEach(tab => {
        tab.addEventListener('click', () => {
            handleTabClick(parseInt(tab.dataset.tab));
        });
    });

    // Onboarding progressions
    let currentSlide = 1;
    const btnOnboardingNext = document.getElementById('btn-onboarding-next');
    if (btnOnboardingNext) {
        btnOnboardingNext.addEventListener('click', () => {
            if (currentSlide < 3) {
                document.getElementById(`slide-${currentSlide}`).classList.remove('active');
                currentSlide++;
                document.getElementById(`slide-${currentSlide}`).classList.add('active');
                
                const dots = document.querySelectorAll('.pagination-dots .dot');
                dots.forEach(d => d.classList.remove('active'));
                if (dots[currentSlide - 1]) dots[currentSlide - 1].classList.add('active');

                if (currentSlide === 3) {
                    btnOnboardingNext.textContent = 'Get Started';
                }
            } else {
                transitionScreen('screen-onboarding', 'screen-auth');
            }
        });
    }

    const btnOnboardingSkip = document.getElementById('btn-onboarding-skip');
    if (btnOnboardingSkip) {
        btnOnboardingSkip.addEventListener('click', () => {
            transitionScreen('screen-onboarding', 'screen-auth');
        });
    }

    // Setup invisible reCAPTCHA for Firebase Phone Authentication if enabled
    if (isRealFirebaseEnabled && typeof firebase !== 'undefined') {
        try {
            window.recaptchaVerifier = new firebase.auth.RecaptchaVerifier('recaptcha-container', {
                'size': 'invisible'
            });
        } catch (e) {
            console.error("reCAPTCHA Setup Error:", e);
        }
    }

    // Phone / OTP Verification inputs auto-tabbing and routing
    const btnSendOtp = document.getElementById('btn-send-otp');
    if (btnSendOtp) {
        btnSendOtp.addEventListener('click', () => {
            const phoneInput = document.getElementById('input-phone').value.trim();
            if (!phoneInput) {
                alert('Please enter a phone number.');
                return;
            }

            if (isRealFirebaseEnabled && typeof firebase !== 'undefined') {
                showNotchNotification('🔐 Contacting Firebase Auth...');
                
                // Clear existing recaptcha element to prevent double rendering if clicked multiple times
                const recaptchaContainer = document.getElementById('recaptcha-container');
                if (recaptchaContainer) recaptchaContainer.innerHTML = '';
                
                try {
                    window.recaptchaVerifier = new firebase.auth.RecaptchaVerifier('recaptcha-container', {
                        'size': 'invisible'
                    });
                    
                    firebase.auth().signInWithPhoneNumber(phoneInput, window.recaptchaVerifier)
                        .then((confirmationResult) => {
                            window.confirmationResult = confirmationResult;
                            showNotchNotification('📨 Verification code sent to your phone!');
                            
                            document.getElementById('auth-phone-step').classList.add('hidden');
                            document.getElementById('auth-otp-step').classList.remove('hidden');
                            
                            const otpBoxes = document.querySelectorAll('.otp-box');
                            if (otpBoxes[0]) otpBoxes[0].focus();
                        })
                        .catch((error) => {
                            console.error("Firebase Send SMS Error:", error);
                            showNotchNotification('❌ Firebase Error: ' + error.message);
                            // Fallback to Demo Mode on failure so user doesn't get blocked
                            setTimeout(() => {
                                showNotchNotification('⚠️ Falling back to Demo Mode.');
                                triggerDemoAuthStep();
                            }, 1800);
                        });
                } catch (e) {
                    console.error("Firebase Sign-in Error:", e);
                    triggerDemoAuthStep();
                }
            } else {
                // Demo Mode Trigger
                showNotchNotification('⚠️ Running in Demo Auth mode. Update firebaseConfig in app.js for real SMS.');
                triggerDemoAuthStep();
            }
        });
    }

    function triggerDemoAuthStep() {
        document.getElementById('auth-phone-step').classList.add('hidden');
        document.getElementById('auth-otp-step').classList.remove('hidden');
        
        // Auto focus on first box and pre-fill code for validation ease in demo mode
        const otpBoxes = document.querySelectorAll('.otp-box');
        if (otpBoxes[0]) {
            otpBoxes[0].focus();
            otpBoxes[0].value = '1';
            otpBoxes[1].value = '2';
            otpBoxes[2].value = '3';
            otpBoxes[3].value = '4';
        }
    }

    // OTP inputs key events
    const otpBoxes = document.querySelectorAll('.otp-box');
    otpBoxes.forEach((box, idx) => {
        box.addEventListener('input', (e) => {
            if (e.target.value.length === 1 && otpBoxes[idx + 1]) {
                otpBoxes[idx + 1].focus();
            }
        });
        box.addEventListener('keydown', (e) => {
            if (e.key === 'Backspace' && !e.target.value && otpBoxes[idx - 1]) {
                otpBoxes[idx - 1].focus();
            }
        });
    });

    const btnVerifyOtp = document.getElementById('btn-verify-otp');
    if (btnVerifyOtp) {
        btnVerifyOtp.addEventListener('click', () => {
            let code = '';
            otpBoxes.forEach(box => code += box.value);
            if (code.length < 4) {
                alert('Please enter the 4-digit code.');
                return;
            }

            if (isRealFirebaseEnabled && window.confirmationResult) {
                showNotchNotification('🔐 Verifying with Firebase...');
                window.confirmationResult.confirm(code)
                    .then((result) => {
                        showNotchNotification('🔐 Real login verified successfully!');
                        transitionScreen('screen-auth', 'screen-home');
                    })
                    .catch((error) => {
                        console.error("Firebase verification failed:", error);
                        showNotchNotification('❌ Incorrect code: ' + error.message);
                    });
            } else {
                // Demo Mode verification success
                showNotchNotification('🔐 Login verified successfully!');
                transitionScreen('screen-auth', 'screen-home');
            }
        });
    }

    const btnResendOtp = document.getElementById('btn-resend-otp');
    if (btnResendOtp) {
        btnResendOtp.addEventListener('click', () => {
            const phoneInput = document.getElementById('input-phone').value.trim();
            if (isRealFirebaseEnabled && window.confirmationResult) {
                showNotchNotification('🔄 Requesting resend...');
                document.getElementById('btn-send-otp').click();
            } else {
                alert(`🔄 OTP code resent to ${phoneInput || '+1 (555) 987-6543'}!`);
            }
        });
    }

    // Motivation Tips Trigger
    const btnNotification = document.getElementById('btn-notification');
    if (btnNotification) {
        btnNotification.addEventListener('click', () => {
            alert('🔔 AI Advisor Tip: Walking for just 10 minutes after a meal stabilizes blood sugar levels and boosts active calorie burn by 15%!');
        });
    }

    // Dashboard Quick Actions Route mappings
    document.getElementById('qa-add-workout').addEventListener('click', () => {
        transitionScreen('screen-home', 'screen-add-workout');
    });
    
    document.getElementById('qa-log-activity').addEventListener('click', () => {
        transitionScreen('screen-home', 'screen-log-activity');
    });

    document.getElementById('qa-water').addEventListener('click', () => {
        transitionScreen('screen-home', 'screen-water');
    });

    document.getElementById('qa-body-stats').addEventListener('click', () => {
        transitionScreen('screen-home', 'screen-bodystats');
    });

    document.getElementById('qa-sleep-mood').addEventListener('click', () => {
        transitionScreen('screen-home', 'screen-sleep-mood');
    });

    const qaDietMeals = document.getElementById('qa-diet-meals');
    if (qaDietMeals) {
        qaDietMeals.addEventListener('click', () => {
            const modal = document.getElementById('modal-ai-meals-tool');
            if (modal) modal.classList.remove('hidden');
            const overlay = document.getElementById('modal-overlay-bg');
            if (overlay) overlay.classList.remove('hidden');
        });
    }

    // Form screen back mappings
    document.getElementById('back-add-workout').addEventListener('click', () => {
        transitionScreen('screen-add-workout', 'screen-home');
    });

    document.getElementById('back-log-activity').addEventListener('click', () => {
        transitionScreen('screen-log-activity', 'screen-home');
    });

    document.getElementById('back-bodystats').addEventListener('click', () => {
        transitionScreen('screen-bodystats', 'screen-home');
    });

    document.getElementById('back-water').addEventListener('click', () => {
        transitionScreen('screen-water', 'screen-home');
    });

    document.getElementById('back-workout-details').addEventListener('click', () => {
        transitionScreen('screen-workout-details', 'screen-workouts');
    });

    document.getElementById('back-sleep-mood').addEventListener('click', () => {
        transitionScreen('screen-sleep-mood', 'screen-home');
    });

    // Add Workout selection toggling
    const catCards = document.querySelectorAll('#screen-add-workout .cat-icon-card[data-cat]');
    catCards.forEach(card => {
        card.addEventListener('click', () => {
            catCards.forEach(c => c.classList.remove('active'));
            card.classList.add('active');
            document.getElementById('add-workout-select').value = card.dataset.cat;
        });
    });

    // Steppers inside Add Workout
    let duration = 60;
    let calories = 450;
    
    document.getElementById('btn-duration-minus').addEventListener('click', () => {
        if (duration > 5) duration -= 5;
        document.getElementById('add-duration-val').textContent = duration;
    });
    document.getElementById('btn-duration-plus').addEventListener('click', () => {
        duration += 5;
        document.getElementById('add-duration-val').textContent = duration;
    });

    document.getElementById('btn-calories-minus').addEventListener('click', () => {
        if (calories > 10) calories -= 10;
        document.getElementById('add-calories-val').textContent = calories;
    });
    document.getElementById('btn-calories-plus').addEventListener('click', () => {
        calories += 10;
        document.getElementById('add-calories-val').textContent = calories;
    });

    // Save Workout
    document.getElementById('btn-save-workout').addEventListener('click', () => {
        const cat = document.getElementById('add-workout-select').value;
        const newW = {
            id: 'w_' + Date.now(),
            name: cat + ' Session',
            durationMinutes: duration,
            caloriesBurned: calories,
            category: cat,
            date: '2026-05-28'
        };

        state.workouts.unshift(newW);
        state.today.caloriesBurned += calories;
        state.today.workoutDuration += duration;
        if (cat === 'Running') state.today.steps += (duration * 130);

        updateDashboardUI();
        renderWorkoutsList();
        generateCalendarDays(4, 2026); // Redraw calendar
        generateProgCalendarDays(progCalMonthIdx, progCalYearVal); // Redraw Progress Calendar
        saveStateToLocalStorage();
        
        transitionScreen('screen-add-workout', 'screen-home');
        showNotchNotification(`🏋️ Saved ${cat} session! Calories burned: +${calories} kcal.`);
    });

    // Log Activity selector cards
    const actCards = document.querySelectorAll('#screen-log-activity .cat-icon-card[data-act]');
    actCards.forEach(card => {
        card.addEventListener('click', () => {
            actCards.forEach(c => c.classList.remove('active'));
            card.classList.add('active');
            document.getElementById('log-activity-select').value = card.dataset.act;
        });
    });

    // Steppers inside Log Activity
    let logSteps = 8000;
    let logCalories = 320;
    
    document.getElementById('btn-steps-minus').addEventListener('click', () => {
        if (logSteps > 500) logSteps -= 500;
        document.getElementById('log-steps-val').textContent = logSteps;
    });
    document.getElementById('btn-steps-plus').addEventListener('click', () => {
        logSteps += 500;
        document.getElementById('log-steps-val').textContent = logSteps;
    });

    document.getElementById('btn-log-calories-minus').addEventListener('click', () => {
        if (logCalories > 20) logCalories -= 20;
        document.getElementById('log-calories-val').textContent = logCalories;
    });
    document.getElementById('btn-log-calories-plus').addEventListener('click', () => {
        logCalories += 20;
        document.getElementById('log-calories-val').textContent = logCalories;
    });

    document.getElementById('btn-save-activity').addEventListener('click', () => {
        state.today.steps += logSteps;
        state.today.caloriesBurned += logCalories;

        updateDashboardUI();
        saveStateToLocalStorage();
        transitionScreen('screen-log-activity', 'screen-home');
        showNotchNotification(`👣 Activity logged: +${logSteps.toLocaleString()} steps today!`);
    });

    // ========================================================
    // PROGRESS DASHBOARD 3-TAB VIEW CONTROLLERS
    // ========================================================
    const tabWeekly = document.getElementById('tab-btn-summary');
    const tabMonthly = document.getElementById('tab-btn-progress');
    const tabCalendar = document.getElementById('tab-btn-calendar');
    
    if (tabWeekly && tabMonthly && tabCalendar) {
        const tabsList = [tabWeekly, tabMonthly, tabCalendar];
        const tabBodies = [
            document.getElementById('tab-body-summary'),
            document.getElementById('tab-body-monthly'),
            document.getElementById('tab-body-calendar')
        ];

        tabsList.forEach((tab, index) => {
            tab.addEventListener('click', () => {
                tabsList.forEach(t => t.classList.remove('active'));
                tabBodies.forEach(tb => tb.classList.add('hidden'));

                tab.classList.add('active');
                tabBodies[index].classList.remove('hidden');

                if (tab === tabCalendar) {
                    generateProgCalendarDays(progCalMonthIdx, progCalYearVal);
                }
            });
        });
    }

    // Month-wise calendar month switcher buttons
    const btnProgCalPrev = document.getElementById('btn-prog-cal-prev');
    const btnProgCalNext = document.getElementById('btn-prog-cal-next');
    
    if (btnProgCalPrev) {
        btnProgCalPrev.addEventListener('click', () => {
            progCalMonthIdx--;
            if (progCalMonthIdx < 0) {
                progCalMonthIdx = 11;
                progCalYearVal--;
            }
            updateProgCalHeader();
            generateProgCalendarDays(progCalMonthIdx, progCalYearVal);
        });
    }
    if (btnProgCalNext) {
        btnProgCalNext.addEventListener('click', () => {
            progCalMonthIdx++;
            if (progCalMonthIdx > 11) {
                progCalMonthIdx = 0;
                progCalYearVal++;
            }
            updateProgCalHeader();
            generateProgCalendarDays(progCalMonthIdx, progCalYearVal);
        });
    }

    // Water Incrementors
    document.getElementById('btn-water-plus-step').addEventListener('click', () => {
        addWaterMl(250);
    });

    document.getElementById('btn-water-minus-step').addEventListener('click', () => {
        if (state.waterLogs.length > 0) {
            const popped = state.waterLogs.shift();
            state.today.waterIntakeMl -= popped.amountMl;
            renderWaterLogsList();
            updateDashboardUI();
            saveStateToLocalStorage();
        }
    });

    document.getElementById('btn-water-quick-add').addEventListener('click', () => {
        addWaterMl(250);
    });

    // PDF mock downloader
    document.getElementById('btn-export-pdf').addEventListener('click', () => {
        document.getElementById('pdf-modal').classList.remove('hidden');
        document.getElementById('modal-overlay-bg').classList.remove('hidden');
    });

    document.getElementById('btn-download-pdf-real').addEventListener('click', () => {
        document.getElementById('pdf-modal').classList.add('hidden');
        document.getElementById('modal-overlay-bg').classList.add('hidden');
        alert('📥 Downloading PDF: Weekly FitLife Report saved to Downloads!');
    });

    // Sleep steppers controls
    let sleepHours = 7.5;
    document.getElementById('btn-sleep-minus').addEventListener('click', () => {
        if (sleepHours > 0.5) sleepHours -= 0.5;
        document.getElementById('sleep-hours-val').textContent = sleepHours.toFixed(1);
    });
    document.getElementById('btn-sleep-plus').addEventListener('click', () => {
        sleepHours += 0.5;
        document.getElementById('sleep-hours-val').textContent = sleepHours.toFixed(1);
    });

    // Selectable mood emoji cards
    const moodCards = document.querySelectorAll('.mood-emoji-card');
    moodCards.forEach(card => {
        card.addEventListener('click', () => {
            moodCards.forEach(c => c.classList.remove('active'));
            card.classList.add('active');
            state.today.mood = card.dataset.mood;
        });
    });

    // Save sleep & mood logs
    document.getElementById('btn-save-sleep-mood').addEventListener('click', () => {
        state.today.sleepHours = sleepHours;
        state.profile.xp += 50;
        
        updateDashboardUI();
        saveStateToLocalStorage();
        transitionScreen('screen-sleep-mood', 'screen-home');
        showNotchNotification(`🌙 Sleep & Mood logged: ${sleepHours} hrs of rest. Gained +50 XP.`);
    });

    // ========================================================
    // ADVANCED AI ENGINE TAB CONTROLLERS & ACTIONS
    // ========================================================
    const tabAiChat = document.getElementById('tab-btn-ai-chat');
    const tabAiMeals = document.getElementById('tab-btn-ai-meals');
    const tabAiHub = document.getElementById('tab-btn-ai-hub');
    
    if (tabAiChat && tabAiMeals && tabAiHub) {
        tabAiChat.addEventListener('click', () => {
            tabAiChat.classList.add('active');
            tabAiMeals.classList.remove('active');
            tabAiHub.classList.remove('active');
            document.getElementById('tab-body-ai-chat').classList.remove('hidden');
            document.getElementById('tab-body-ai-meals').classList.add('hidden');
            document.getElementById('tab-body-ai-hub').classList.add('hidden');
        });

        tabAiMeals.addEventListener('click', () => {
            tabAiChat.classList.remove('active');
            tabAiMeals.classList.add('active');
            tabAiHub.classList.remove('active');
            document.getElementById('tab-body-ai-chat').classList.add('hidden');
            document.getElementById('tab-body-ai-meals').classList.remove('hidden');
            document.getElementById('tab-body-ai-hub').classList.add('hidden');
        });

        tabAiHub.addEventListener('click', () => {
            tabAiChat.classList.remove('active');
            tabAiMeals.classList.remove('active');
            tabAiHub.classList.add('active');
            document.getElementById('tab-body-ai-chat').classList.add('hidden');
            document.getElementById('tab-body-ai-meals').classList.add('hidden');
            document.getElementById('tab-body-ai-hub').classList.remove('hidden');
        });
    }

    // AI Calorie Meal Macro scanner scanner action
    const btnAiMealScan = document.getElementById('btn-ai-meal-scan');
    if (btnAiMealScan) {
        btnAiMealScan.addEventListener('click', () => {
            const text = document.getElementById('input-ai-meal-text').value.toLowerCase().trim();
            if (!text) {
                alert('Please describe what you ate first!');
                return;
            }
            
            // Heuristics estimations
            let cals = 350;
            let protein = 15;
            let carbs = 40;
            
            if (text.includes('egg')) {
                cals = 220; protein = 18; carbs = 4;
            } else if (text.includes('oats') || text.includes('oatmeal') || text.includes('banana')) {
                cals = 310; protein = 11; carbs = 58;
            } else if (text.includes('chicken') || text.includes('rice') || text.includes('meat')) {
                cals = 540; protein = 42; carbs = 60;
            } else if (text.includes('salad') || text.includes('apple') || text.includes('toast')) {
                cals = 160; protein = 5; carbs = 22;
            } else if (text.includes('shake') || text.includes('protein') || text.includes('milk')) {
                cals = 260; protein = 32; carbs = 12;
            }
            
            document.getElementById('ai-meal-cals').textContent = cals;
            document.getElementById('ai-meal-protein').textContent = protein + 'g';
            document.getElementById('ai-meal-carbs').textContent = carbs + 'g';
            document.getElementById('ai-meal-results').classList.remove('hidden');
            
            btnAiMealScan.dataset.lastScannedCals = cals;
        });
    }

    const btnAiMealLog = document.getElementById('btn-ai-meal-log');
    if (btnAiMealLog) {
        btnAiMealLog.addEventListener('click', () => {
            const scannedCals = parseInt(btnAiMealScan.dataset.lastScannedCals || "320");
            state.today.caloriesBurned += scannedCals;
            updateDashboardUI();
            
            alert(`🍏 Success: Added ${scannedCals} kcal to today's log!`);
            document.getElementById('ai-meal-results').classList.add('hidden');
            document.getElementById('input-ai-meal-text').value = '';
        });
    }

    // ========================================================
    // AVATAR FILE PICKER & UI SYNCS
    // ========================================================
    const avatarInput = document.getElementById('input-avatar-upload');
    const avatarProfileBtn = document.getElementById('btn-avatar-profile-link');
    
    if (avatarProfileBtn && avatarInput) {
        avatarProfileBtn.addEventListener('click', () => {
            avatarInput.click();
        });
        
        avatarInput.addEventListener('change', (e) => {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = (event) => {
                    const base64Data = event.target.result;
                    localStorage.setItem('fitlife_avatar', base64Data);
                    syncAvatarUI(base64Data);
                    showNotchNotification('📸 Profile picture uploaded successfully!');
                };
                reader.readAsDataURL(file);
            }
        });
    }

    // ========================================================
    // 22 DYNAMIC SPECIALIZED AI CALCULATORS ENGINE
    // ========================================================
    let currentSelectedTool = '';
    const aiToolCards = document.querySelectorAll('.ai-tool-card[data-tool]');
    const aiHubModal = document.getElementById('modal-ai-hub-tool');
    const aiHubTitle = document.getElementById('ai-hub-tool-title');
    const aiHubDesc = document.getElementById('ai-hub-tool-description');
    const aiHubInputs = document.getElementById('ai-hub-tool-inputs');
    const aiHubResults = document.getElementById('ai-hub-tool-results');
    const aiHubResultText = document.getElementById('ai-hub-tool-result-text');
    const modalOverlay = document.getElementById('modal-overlay-bg');
    
    const toolDetails = {
        vo2max: {
            title: "VO2 Max Estimator",
            desc: "Predicts the maximum volume of oxygen your body can utilize during exercise based on resting heart rate.",
            inputs: [
                { id: "v-age", label: "Age (years)", type: "number", value: "25" },
                { id: "v-hr", label: "Resting Heart Rate (bpm)", type: "number", value: "65" }
            ],
            calc: (inputs) => {
                const age = parseFloat(inputs["v-age"]);
                const hr = parseFloat(inputs["v-hr"]);
                const vo2 = (15.3 * (220 - age)) / hr;
                return `Your estimated VO2 Max is **${vo2.toFixed(1)} ml/kg/min**.<br><br>*AI Coach Tip:* Your aerobic fitness score is Excellent. Target 180 min of moderate-intensity zone 2 cardio per week to improve cardiovascular endurance.`;
            }
        },
        muscleheat: {
            title: "Muscle Heatmap Analyzer",
            desc: "Estimates hyperemic heat and active muscle activation levels from your recent lifting workouts.",
            inputs: [
                { id: "mh-lifts", label: "Lifts Logged This Week", type: "number", value: "4" },
                { id: "mh-intensity", label: "Avg Intensity Level (1-10)", type: "number", value: "8" }
            ],
            calc: (inputs) => {
                const lifts = parseFloat(inputs["mh-lifts"]);
                const intense = parseFloat(inputs["mh-intensity"]);
                const heat = Math.min((lifts * intense * 1.25), 100);
                return `Muscle hyperemic level: **${heat.toFixed(0)}% activated** (High Zone).<br><br>*AI Coach Tip:* Quadriceps and Chest are in peak hyperthermic activation. We recommend dedicating tomorrow as a recovery leg stretch phase to avoid overload.`;
            }
        },
        bmr: {
            title: "BMR Calculator",
            desc: "Computes your Basal Metabolic Rate using the Harris-Benedict formula (calories burned at absolute rest).",
            inputs: [
                { id: "b-weight", label: "Weight (kg)", type: "number", value: "72" },
                { id: "b-height", label: "Height (cm)", type: "number", value: "175" },
                { id: "b-age", label: "Age (years)", type: "number", value: "26" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["b-weight"]);
                const h = parseFloat(inputs["b-height"]);
                const a = parseFloat(inputs["b-age"]);
                const bmr = 88.362 + (13.397 * w) + (4.799 * h) - (5.677 * a);
                return `Your Basal Metabolic Rate is **${bmr.toFixed(0)} kcal/day**.<br><br>*AI Coach Tip:* You consume this energy simply maintaining basic vital physiological life support functions. Use this as your baseline for calculations.`;
            }
        },
        hrv: {
            title: "Stress HRV Analyzer",
            desc: "Estimates autonomic heart rate variability (rMSSD) based on resting heart beats variance.",
            inputs: [
                { id: "h-var", label: "Inter-beat Variance (ms)", type: "number", value: "55" }
            ],
            calc: (inputs) => {
                const v = parseFloat(inputs["h-var"]);
                let status = "Balanced";
                if (v < 30) status = "Elevated Autonomic Stress";
                else if (v > 70) status = "Optimized / Highly Rested";
                return `Autonomic HRV: **${v} ms** (${status}).<br><br>*AI Coach Tip:* Your autonomic system shows steady homeostasis. We recommend engaging in 5 min deep diaphragmatic breathing today to maintain stress resilience.`;
            }
        },
        recovery: {
            title: "Recovery Readiness Index",
            desc: "Evaluates muscular fatigue, sleep history, and nervous strain to yield a total daily readiness percentage.",
            inputs: [
                { id: "r-sleep", label: "Sleep Duration (hours)", type: "number", value: "7.5" },
                { id: "r-sore", label: "Muscle Soreness (1-10)", type: "number", value: "3" }
            ],
            calc: (inputs) => {
                const s = parseFloat(inputs["r-sleep"]);
                const sore = parseFloat(inputs["r-sore"]);
                const ready = Math.min(((s / 8.0) * 80 + (10 - sore) * 2), 100);
                return `Daily Readiness: **${ready.toFixed(0)}% Ready**.<br><br>*AI Coach Tip:* Perfect day for a heavy progressive overload training. Your nervous system and muscle fibers are highly receptive to high output.`;
            }
        },
        sweat: {
            title: "Hydration Sweat Rate",
            desc: "Calculates estimated fluid loss in milliliters per hour under average performance sweat conditions.",
            inputs: [
                { id: "sw-temp", label: "Ambient Temp (°C)", type: "number", value: "28" },
                { id: "sw-dur", label: "Exercise Duration (min)", type: "number", value: "60" }
            ],
            calc: (inputs) => {
                const t = parseFloat(inputs["sw-temp"]);
                const d = parseFloat(inputs["sw-dur"]);
                const sweat = (t * 15) + (d * 8);
                return `Estimated Sweat Loss: **${sweat.toFixed(0)} ml/hr**.<br><br>*AI Coach Tip:* To prevent fatigue and plasma volume drop, drink at least ${Math.round(sweat * 1.2)} ml of water containing electrolytes during your sweat window.`;
            }
        },
        sleepcycle: {
            title: "Sleep Cycle Optimizer",
            desc: "Calculates optimal sleeping windows aligning with standard 90-minute REM cycles for feeling fully refreshed.",
            inputs: [
                { id: "sl-wake", label: "Target Wake Up Time", type: "time", value: "06:30" }
            ],
            calc: (inputs) => {
                return `Ideal bedtime slots: **11:00 PM** or **09:30 PM**.<br><br>*AI Coach Tip:* Going to sleep during these cycles ensures waking at the culmination of a REM cycle rather than deep non-REM stages, neutralizing morning grogginess.`;
            }
        },
        stride: {
            title: "Stride Length & Cadence Track",
            desc: "Calculates estimated stride lengths and speed metrics from active heights and step cadences.",
            inputs: [
                { id: "st-height", label: "Height (cm)", type: "number", value: "175" },
                { id: "st-cadence", label: "Cadence (steps/min)", type: "number", value: "165" }
            ],
            calc: (inputs) => {
                const h = parseFloat(inputs["st-height"]);
                const c = parseFloat(inputs["st-cadence"]);
                const len = h * 0.413;
                const speed = (len * c * 60) / 100000;
                return `Estimated Stride Length: **${len.toFixed(1)} cm**.<br>Running Speed: **${speed.toFixed(1)} km/h**.<br><br>*AI Coach Tip:* Your cadence is very stable. Increasing cadence to 175 steps/min reduces knee impact forces.`;
            }
        },
        bodyfat: {
            title: "Body Fat (US Navy Method)",
            desc: "Computes estimated body fat percentage using standard circumferences.",
            inputs: [
                { id: "bf-waist", label: "Waist Circumference (cm)", type: "number", value: "82" },
                { id: "bf-neck", label: "Neck Circumference (cm)", type: "number", value: "38" },
                { id: "bf-height", label: "Height (cm)", type: "number", value: "175" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["bf-waist"]);
                const n = parseFloat(inputs["bf-neck"]);
                const h = parseFloat(inputs["bf-height"]);
                const bf = 86.010 * Math.log10(w - n) - 70.041 * Math.log10(h) + 36.76;
                return `Estimated Body Fat: **${bf.toFixed(1)}%**.<br><br>*AI Coach Tip:* Your body composition lies in the Lean athlete category. Keep doing strength training to sustain muscle density.`;
            }
        },
        onerep: {
            title: "One-Rep Max (1RM)",
            desc: "Estimates absolute single rep maximal lifting load utilizing Brzycki's muscular strength equation.",
            inputs: [
                { id: "or-weight", label: "Weight Lifted (kg)", type: "number", value: "80" },
                { id: "or-reps", label: "Reps Performed", type: "number", value: "8" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["or-weight"]);
                const r = parseFloat(inputs["or-reps"]);
                const max = w / (1.0278 - (0.0278 * r));
                return `Estimated 1-Rep Max: **${max.toFixed(1)} kg**.<br><br>*AI Coach Tip:* For hypertrophy training, construct working sets at 70-80% of 1RM (approx ${Math.round(max * 0.75)} kg) for 8 to 12 reps.`;
            }
        },
        macro: {
            title: "Macronutrient Splitter",
            desc: "Calculates daily grams of Protein, Carbs, and Fats matching total calories.",
            inputs: [
                { id: "mc-cals", label: "Daily Calories Target (kcal)", type: "number", value: "2000" },
                { id: "mc-split", label: "Macro Split Plan", type: "select", options: ["Balanced (40/30/30)", "Keto (5/25/70)", "High Protein (30/40/30)"] }
            ],
            calc: (inputs) => {
                const c = parseFloat(inputs["mc-cals"]);
                const split = inputs["mc-split"];
                let p, carb, f;
                if (split.includes("Keto")) {
                    p = (c * 0.25) / 4; carb = (c * 0.05) / 4; f = (c * 0.70) / 9;
                } else if (split.includes("High Protein")) {
                    p = (c * 0.40) / 4; carb = (c * 0.30) / 4; f = (c * 0.30) / 9;
                } else {
                    p = (c * 0.30) / 4; carb = (c * 0.40) / 4; f = (c * 0.30) / 9;
                }
                return `Daily Split Plan: **${split}**<br>• Protein: **${p.toFixed(0)}g**<br>• Carbs: **${carb.toFixed(0)}g**<br>• Fats: **${f.toFixed(0)}g**<br><br>*AI Coach Tip:* High Protein promotes muscle repair. Fuel workouts with complex clean carbs.`;
            }
        },
        whr: {
            title: "Waist-to-Height Ratio",
            desc: "Identifies cardiovascular stress risks using simple anthropometric relationships.",
            inputs: [
                { id: "wh-waist", label: "Waist Circumference (cm)", type: "number", value: "82" },
                { id: "wh-height", label: "Height (cm)", type: "number", value: "175" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["wh-waist"]);
                const h = parseFloat(inputs["wh-height"]);
                const ratio = w / h;
                let status = "Extremely Healthy";
                if (ratio >= 0.5) status = "Increased Visceral Risk";
                return `Waist-to-Height Ratio: **${ratio.toFixed(2)}** (${status}).<br><br>*AI Coach Tip:* Your score is in the excellent zone (below 0.50). High indices indicate abdominal obesity visceral strains. Keep active.`;
            }
        },
        tdee: {
            title: "Total Daily Expenditure (TDEE)",
            desc: "Finds daily active energy burned factoring in baseline metabolic rate and training activity indices.",
            inputs: [
                { id: "td-bmr", label: "BMR Baseline (kcal)", type: "number", value: "1650" },
                { id: "td-act", label: "Physical Activity Index", type: "select", options: ["Lightly Active (1.375)", "Moderately Active (1.55)", "Very Active (1.725)"] }
            ],
            calc: (inputs) => {
                const bmr = parseFloat(inputs["td-bmr"]);
                const act = inputs["td-act"];
                let mult = 1.375;
                if (act.includes("1.55")) mult = 1.55;
                else if (act.includes("1.725")) mult = 1.725;
                const tdee = bmr * mult;
                return `Daily Maintenance TDEE: **${tdee.toFixed(0)} kcal**.<br><br>*AI Coach Tip:* Eat **${(tdee - 400).toFixed(0)} kcal** daily to burn fat cleanly, or **${(tdee + 300).toFixed(0)} kcal** to gain clean muscle tissues.`;
            }
        },
        ibw: {
            title: "Ideal Body Weight",
            desc: "Predicts healthy physical target weights utilizing the Devine formulas.",
            inputs: [
                { id: "ib-height", label: "Height (cm)", type: "number", value: "175" }
            ],
            calc: (inputs) => {
                const h = parseFloat(inputs["ib-height"]);
                const inchesOver = (h / 2.54) - 60;
                const ibw = 50.0 + (2.3 * inchesOver);
                return `Ideal Target Weight: **${ibw.toFixed(1)} kg**.<br><br>*AI Coach Tip:* This is an estimated reference weight. True healthy indices depend heavily on actual lean muscle mass percentage and skeleton structures.`;
            }
        },
        aerobic: {
            title: "Aerobic Limit Threshold",
            desc: "Predicts the precise heart beat limit matching your high aerobic zone baseline thresholds.",
            inputs: [
                { id: "ae-age", label: "Age (years)", type: "number", value: "25" }
            ],
            calc: (inputs) => {
                const age = parseFloat(inputs["ae-age"]);
                const limit = (220 - age) * 0.70;
                return `Aerobic Threshold: **${limit.toFixed(0)} bpm**.<br><br>*AI Coach Tip:* Train right below this heart rate threshold to maximize aerobic lipid burning without accumulating systemic muscle lactate.`;
            }
        },
        injury: {
            title: "Injury Risk Scorecard",
            desc: "Analyzes joint loads and active strain metrics to predict physical stress hazard rates.",
            inputs: [
                { id: "in-sleep", label: "Sleep Last Night (hours)", type: "number", value: "7.5" },
                { id: "in-rest", label: "Rest Days Taken This Week", type: "number", value: "2" }
            ],
            calc: (inputs) => {
                const s = parseFloat(inputs["in-sleep"]);
                const r = parseFloat(inputs["in-rest"]);
                let score = "Low Injury Hazard";
                if (s < 6.0 || r < 1) score = "Critical Strain - Highly Vulnerable";
                else if (s < 7.0) score = "Medium Joint Risk";
                return `Hazard Classification: **${score}**.<br><br>*AI Coach Tip:* Prioritize joint recovery and recovery protocols. Ensure thorough static muscle warm-ups before lifting heavy weights.`;
            }
        },
        heartrate: {
            title: "HR Zones Optimizer",
            desc: "Finds perfect fitness heart beat zones to guide fat loss, recovery, and anaerobic cardios.",
            inputs: [
                { id: "hr-age", label: "Age (years)", type: "number", value: "25" }
            ],
            calc: (inputs) => {
                const age = parseFloat(inputs["hr-age"]);
                const max = 220 - age;
                return `Autonomic Target Zones:<br>• Zone 1 Active Recovery: **${Math.round(max*0.5)} - ${Math.round(max*0.6)} bpm**<br>• Zone 2 Aerobic Fat Loss: **${Math.round(max*0.6)} - ${Math.round(max*0.7)} bpm**<br>• Zone 3 Anaerobic Power: **${Math.round(max*0.8)} - ${Math.round(max*0.9)} bpm**`;
            }
        },
        bonedensity: {
            title: "Bone Density Index",
            desc: "Estimates bone structural integrity based on resistance activity indicators.",
            inputs: [
                { id: "bd-age", label: "Age (years)", type: "number", value: "25" },
                { id: "bd-strength", label: "Strength Training (days/wk)", type: "number", value: "3" }
            ],
            calc: (inputs) => {
                const strength = parseFloat(inputs["bd-strength"]);
                const density = 90 + (strength * 2);
                return `Estimated Bone Density Index: **${density.toFixed(0)}/100** (Excellent).<br><br>*AI Coach Tip:* Weight-bearing progressive resistance exercises trigger osteoblast bone mineral deposition. Excellent work keeping active!`;
            }
        },
        ffmi: {
            title: "Fat-Free Mass Index (FFMI)",
            desc: "Determines physical muscle index targets for heavy lifting athletes.",
            inputs: [
                { id: "ff-weight", label: "Weight (kg)", type: "number", value: "72" },
                { id: "ff-fat", label: "Body Fat %", type: "number", value: "18" },
                { id: "ff-height", label: "Height (cm)", type: "number", value: "175" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["ff-weight"]);
                const f = parseFloat(inputs["ff-fat"]) / 100;
                const h = parseFloat(inputs["ff-height"]) / 100;
                const ffm = w * (1 - f);
                const ffmi = ffm / (h * h);
                return `Fat-Free Mass Index: **${ffmi.toFixed(1)}** (Healthy Normal).<br><br>*AI Coach Tip:* Your athletic index reflects prime muscular integrity. Score ranges 22-25 denote highly muscular lifters.`;
            }
        },
        glycemic: {
            title: "Glycemic Load Estimator",
            desc: "Estimates blood glucose impacts for specific dietary carb portions.",
            inputs: [
                { id: "gl-gi", label: "Glycemic Index of Food", type: "number", value: "55" },
                { id: "gl-carbs", label: "Net Carbs In Serving (g)", type: "number", value: "30" }
            ],
            calc: (inputs) => {
                const gi = parseFloat(inputs["gl-gi"]);
                const carbs = parseFloat(inputs["gl-carbs"]);
                const gl = (gi * carbs) / 100;
                let rating = "Low Impact";
                if (gl > 20) rating = "High Glucose Surge";
                else if (gl >= 11) rating = "Moderate Surge";
                return `Food Glycemic Load: **${gl.toFixed(1)}** (${rating}).<br><br>*AI Coach Tip:* Sticking to low-glycemic loads (below 10) prevents severe insulin spikes and optimizes sustained fat oxidation.`;
            }
        },
        waterindex: {
            title: "Daily Hydration Index",
            desc: "Estimates baseline daily fluid volume factoring in exercise hours.",
            inputs: [
                { id: "wi-weight", label: "Weight (kg)", type: "number", value: "72" },
                { id: "wi-exercise", label: "Exercise Hour Target (min)", type: "number", value: "60" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["wi-weight"]);
                const ex = parseFloat(inputs["wi-exercise"]);
                const base = w * 35; // 35ml per kg
                const extra = (ex / 30) * 350;
                const total = base + extra;
                return `Optimized Hydration Goal: **${Math.round(total)} ml/day** (${(total/1000).toFixed(1)} Liters).<br><br>*AI Coach Tip:* Drink in consistent 250ml intervals throughout the day to boost cellular hydration and maintain active metabolism.`;
            }
        },
        mets: {
            title: "METs Active Multiplier",
            desc: "Estimates energetic metabolic outputs (kcal) based on performance intensites.",
            inputs: [
                { id: "mt-met", label: "Activity MET Category", type: "select", options: ["Running Brisk (11.5 METs)", "General Lifting (6.0 METs)", "General Walking (3.8 METs)", "Cycling Light (8.0 METs)"] },
                { id: "mt-weight", label: "Weight (kg)", type: "number", value: "72" },
                { id: "mt-dur", label: "Duration (minutes)", type: "number", value: "60" }
            ],
            calc: (inputs) => {
                const cat = inputs["mt-met"];
                const w = parseFloat(inputs["mt-weight"]);
                const d = parseFloat(inputs["mt-dur"]);
                let met = 6.0;
                if (cat.includes("11.5")) met = 11.5;
                else if (cat.includes("3.8")) met = 3.8;
                else if (cat.includes("8.0")) met = 8.0;
                const burned = met * 3.5 * w / 200 * d;
                return `Active Energy Burned: **${burned.toFixed(0)} kcal**.<br><br>*AI Coach Tip:* Training with high-MET compounds optimizes post-exercise oxygen consumption (EPOC), driving passive lipid oxidation.`;
            }
        },
        sleepquality: {
            title: "AI Sleep Quality Predictor",
            desc: "Predicts sleep efficiency and deep sleep duration based on evening lifestyle factors.",
            inputs: [
                { id: "sq-caffeine", label: "Caffeine Today (mg)", type: "number", value: "100" },
                { id: "sq-screentime", label: "Screen Time Post-8PM (min)", type: "number", value: "30" },
                { id: "sq-intensity", label: "Today's Workout Strain (1-10)", type: "number", value: "7" }
            ],
            calc: (inputs) => {
                const caf = parseFloat(inputs["sq-caffeine"] || "0");
                const scr = parseFloat(inputs["sq-screentime"] || "0");
                const str = parseFloat(inputs["sq-intensity"] || "0");
                const score = Math.max(10, Math.min(100, 95 - (caf * 0.1) - (scr * 0.25) + (str * 1.5)));
                const deep = Math.round(score * 0.25);
                return `Predicted sleep efficiency: **${score.toFixed(0)}%**.<br>Estimated deep sleep: **${deep} min**.<br><br>*AI Coach Tip:* Caffeine and late-night blue light suppress melatonin. Try stopping caffeine 8 hours before bed and screen time 30 min prior to sleep.`;
            }
        },
        sweatrate_adv: {
            title: "AI Electrolyte Replenisher",
            desc: "Estimates dynamic fluid and sweat electrolyte losses under specific workout conditions.",
            inputs: [
                { id: "sr-weight", label: "Body Weight (kg)", type: "number", value: "72" },
                { id: "sr-temp", label: "Ambient Temperature (°C)", type: "number", value: "28" },
                { id: "sr-duration", label: "Exercise Duration (min)", type: "number", value: "60" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["sr-weight"] || "70");
                const t = parseFloat(inputs["sr-temp"] || "20");
                const d = parseFloat(inputs["sr-duration"] || "60");
                const sweatLit = (t * 0.015 + w * 0.005) * (d / 60);
                const sodiumMg = Math.round(sweatLit * 900);
                const potassiumMg = Math.round(sweatLit * 200);
                return `Predicted fluid loss: **${sweatLit.toFixed(2)} Liters**.<br>Required Sodium replenishment: **${sodiumMg} mg**.<br>Required Potassium replenishment: **${potassiumMg} mg**.<br><br>*AI Coach Tip:* For workouts exceeding 60 mins in these conditions, standard water is insufficient. Rehydrate with an isotonic drink matching these electrolyte scores.`;
            }
        },
        doms: {
            title: "AI Soreness DOMS Predictor",
            desc: "Predicts post-workout muscle soreness duration and peaks based on eccentric load levels.",
            inputs: [
                { id: "ds-eccentric", label: "Eccentric Load Volume", type: "select", options: ["Low / Standard", "Moderate / High (Squats, RDLs)", "Intense Overload"] },
                { id: "ds-soreness", label: "Current Soreness (1-10)", type: "number", value: "2" },
                { id: "ds-hydration", label: "Hydration Consistency (1-10)", type: "number", value: "8" }
            ],
            calc: (inputs) => {
                const ecc = inputs["ds-eccentric"] || "Low";
                const sore = parseFloat(inputs["ds-soreness"] || "2");
                const hyd = parseFloat(inputs["ds-hydration"] || "8");
                let base = 20;
                if (ecc.includes("Moderate")) base = 50;
                if (ecc.includes("Intense")) base = 85;
                const predictedSore = Math.min(10, Math.max(1, (base / 10) + sore - (hyd * 0.3)));
                const peakHrs = predictedSore > 6 ? "36-48 hours" : "24 hours";
                return `Predicted Peak Soreness: **${predictedSore.toFixed(1)} / 10**.<br>Peak discomfort timeframe: **${peakHrs} post-workout**.<br><br>*AI Coach Tip:* Eccentric loading triggers micro-tears in muscle fibers. Prevent severe DOMS by foam rolling for 10 min and drinking 1L of water post-workout.`;
            }
        },
        hr_recovery: {
            title: "AI HR Recovery (HRR) Analyzer",
            desc: "Evaluates cardiac vagal tone using 1-minute post-exercise heart rate drops.",
            inputs: [
                { id: "hrr-peak", label: "Peak Exercise HR (bpm)", type: "number", value: "175" },
                { id: "hrr-post", label: "HR 1-Min Post-Exercise (bpm)", type: "number", value: "145" }
            ],
            calc: (inputs) => {
                const peak = parseFloat(inputs["hrr-peak"] || "170");
                const post = parseFloat(inputs["hrr-post"] || "140");
                const hrr = peak - post;
                let fitness = "Fair";
                if (hrr >= 30) fitness = "Excellent (Athletic)";
                else if (hrr >= 18) fitness = "Good (Active)";
                else if (hrr < 12) fitness = "Poor (Cardiac Strain Risk)";
                return `Heart Rate Recovery (HRR): **${hrr} bpm drop** in 1 min.<br>Cardiac Vagal Tone Fitness: **${fitness}**.<br><br>*AI Coach Tip:* A faster drop in heart rate indicates a highly efficient autonomic nervous system and strong cardiovascular health. Keep up the high-intensity interval training!`;
            }
        },
        pace_predictor: {
            title: "AI Running Pace Predictor",
            desc: "Predicts target race finish times and average mile paces using VO2 Max thresholds.",
            inputs: [
                { id: "pp-distance", label: "Target Race Distance", type: "select", options: ["5 Kilometers", "10 Kilometers", "Half Marathon (21.1K)", "Marathon (42.2K)"] },
                { id: "pp-vo2", label: "Estimated VO2 Max", type: "number", value: "45" }
            ],
            calc: (inputs) => {
                const dist = inputs["pp-distance"] || "5";
                const vo2 = parseFloat(inputs["pp-vo2"] || "45");
                let factor = 1.0;
                let miles = 3.1;
                if (dist.includes("10")) { factor = 2.15; miles = 6.2; }
                else if (dist.includes("Half")) { factor = 4.7; miles = 13.1; }
                else if (dist.includes("Marathon")) { factor = 9.8; miles = 26.2; }
                const vDotTime = (miles * 360) / (vo2 * 0.12);
                const minutes = vDotTime * factor;
                const paceMin = minutes / miles;
                const m = Math.floor(minutes);
                const s = Math.round((minutes - m) * 60);
                const pm = Math.floor(paceMin);
                const ps = Math.round((paceMin - pm) * 60);
                return `Predicted Finish Time: **${m} min ${s} sec**.<br>Predicted Pace: **${pm}:${ps < 10 ? '0' + ps : ps} min/mile**.<br><br>*AI Coach Tip:* Running times are highly correlated with VO2 Max. Build aerobic base through weekly zone 2 running to push this time down.`;
            }
        },
        burnout_risk: {
            title: "AI Fatigue & CNS Burnout Risk",
            desc: "Estimates systemic stress and central nervous system fatigue based on sleep, active volume, and HRV.",
            inputs: [
                { id: "bo-sleep", label: "Sleep Average (hours)", type: "number", value: "7.0" },
                { id: "bo-workouts", label: "Workouts Logged (Past 7 days)", type: "number", value: "5" },
                { id: "bo-hrv", label: "Resting HRV (ms)", type: "number", value: "50" }
            ],
            calc: (inputs) => {
                const s = parseFloat(inputs["bo-sleep"] || "7");
                const w = parseFloat(inputs["bo-workouts"] || "3");
                const h = parseFloat(inputs["bo-hrv"] || "50");
                let score = (10 - s) * 10 + (w * 8) - (h * 0.5);
                score = Math.max(5, Math.min(100, score));
                let classification = "Healthy / Low Risk";
                if (score > 70) classification = "Critical Burnout Threat (CNS Exhausted)";
                else if (score > 45) classification = "Moderate Fatigue Accumulation";
                return `CNS Fatigue Index: **${score.toFixed(0)}%**.<br>Risk Level: **${classification}**.<br><br>*AI Coach Tip:* If index exceeds 45%, prioritize sleep hygiene and hydration, and consider a deload week with lower resistance weights.`;
            }
        },
        workout_generator: {
            title: "AI Custom Workout Plan Generator",
            desc: "Generates customized exercises, sets, and targets based on muscle focus and duration.",
            inputs: [
                { id: "wg-focus", label: "Muscle Group Focus", type: "select", options: ["Full Body", "Upper Body (Push/Pull)", "Lower Body (Legs)", "Core & Abs"] },
                { id: "wg-time", label: "Available Duration (min)", type: "number", value: "45" }
            ],
            calc: (inputs) => {
                const focus = inputs["wg-focus"] || "Full Body";
                const time = parseFloat(inputs["wg-time"] || "45");
                let exercises = [];
                if (focus.includes("Full")) exercises = ["Barbell Squats (3x8)", "Bench Press (3x10)", "Bent Over Rows (3x10)", "Plank (3x60s)"];
                else if (focus.includes("Upper")) exercises = ["Overhead Press (3x8)", "Pull-Ups (3xMax)", "Dumbbell Flys (3x12)", "Bicep Curls (3x15)"];
                else if (focus.includes("Lower")) exercises = ["Romanian Deadlifts (4x10)", "Leg Press (3x12)", "Lunges (3x10 per leg)", "Calf Raises (4x15)"];
                else exercises = ["Hanging Leg Raises (3x12)", "Ab Wheel Rollouts (3x10)", "Russian Twists (3x20)", "Crunches (3x15)"];
                let listHtml = exercises.map(ex => `• **${ex}**`).join("<br>");
                return `AI Customized Workout Routine (${time} Min):<br>${listHtml}<br><br>*AI Coach Tip:* Rest 90s between compound sets. Focus on slow, controlled eccentric contractions for hypertrophy.`;
            }
        },
        calorie_planner: {
            title: "AI Daily Calorie Planner",
            desc: "Calculates precise daily calorie intakes matching specific fitness goals.",
            inputs: [
                { id: "cp-goal", label: "Fitness Goal", type: "select", options: ["Fat Loss / Shred", "Muscle Gain / Bulk", "Maintenance / Body Recomp"] },
                { id: "cp-weight", label: "Body Weight (kg)", type: "number", value: "72" }
            ],
            calc: (inputs) => {
                const goal = inputs["cp-goal"] || "Maintenance";
                const w = parseFloat(inputs["cp-weight"] || "70");
                const base = w * 22;
                let factor = 1.4;
                let target = base * factor;
                let desc = "";
                if (goal.includes("Fat")) { target -= 500; desc = "Deficit target to burn fats cleanly."; }
                else if (goal.includes("Gain")) { target += 350; desc = "Surplus target to fuel muscle synthesis."; }
                else { desc = "Maintenance calories to optimize recomposition."; }
                return `Daily Targeted Intake: **${target.toFixed(0)} kcal/day**.<br>Target Description: **${desc}**<br><br>*AI Coach Tip:* Consume 1.6g - 2.2g of protein per kg of body weight to retain lean tissue during deficit or build new tissue during surplus.`;
            }
        },
        water_retention: {
            title: "AI Water Retention Predictor",
            desc: "Estimates extra subcutaneous fluid storage based on dietary sodium, workouts, and fluid intake.",
            inputs: [
                { id: "wr-sodium", label: "Sodium Intake Level", type: "select", options: ["Low (Clean eating)", "Moderate (Some processed foods)", "High (Fast foods, Salty meals)"] },
                { id: "wr-water", label: "Water Consumed Today (L)", type: "number", value: "2.0" },
                { id: "wr-exercise", label: "Workout Sweating Intensity", type: "select", options: ["Low", "Medium", "High"] }
            ],
            calc: (inputs) => {
                const sod = inputs["wr-sodium"] || "Moderate";
                const wat = parseFloat(inputs["wr-water"] || "2");
                const exe = inputs["wr-exercise"] || "Medium";
                let risk = "Minimal Retention";
                let retainedMl = 100;
                if (sod.includes("High")) { retainedMl += 800; risk = "Moderate Fluid Retention"; }
                else if (sod.includes("Moderate")) { retainedMl += 300; }
                if (wat < 2.5) { retainedMl += 400; risk = "High Retention (Dehydration Safe Mode)"; }
                if (exe.includes("High")) { retainedMl -= 300; }
                return `Estimated Retained Fluid: **+${retainedMl} ml**.<br>Retention Level: **${risk}**.<br><br>*AI Coach Tip:* High sodium and low water intake force the kidneys to conserve water, creating bloating. Flush out retained fluids by drinking more water.`;
            }
        },
        golden_ratio: {
            title: "AI Ideal Body Dimensions",
            desc: "Computes targeted golden ratio muscle sizes tailored to bone structures.",
            inputs: [
                { id: "gr-wrist", label: "Wrist Circumference (cm)", type: "number", value: "17.5" },
                { id: "gr-height", label: "Height (cm)", type: "number", value: "175" }
            ],
            calc: (inputs) => {
                const wrist = parseFloat(inputs["gr-wrist"] || "17");
                const height = parseFloat(inputs["gr-height"] || "175");
                const chest = wrist * 6.5;
                const waist = chest * 0.70;
                const arms = wrist * 2.52;
                const thighs = chest * 0.53;
                return `Target Aesthetic Dimensions:<br>• Chest: **${chest.toFixed(1)} cm**<br>• Waist: **${waist.toFixed(1)} cm**<br>• Arm Size: **${arms.toFixed(1)} cm**<br>• Thigh Size: **${thighs.toFixed(1)} cm**<br><br>*AI Coach Tip:* These targets are based on classical Greek ratios scaled to skeletal size. Aim for symmetrical muscular growth.`;
            }
        },
        longevity: {
            title: "AI Biological Age & Longevity",
            desc: "Forecasts cardiovascular age and cellular wellness indicators using steps and resting heart rate.",
            inputs: [
                { id: "lg-age", label: "Chronological Age", type: "number", value: "26" },
                { id: "lg-hr", label: "Resting Heart Rate (bpm)", type: "number", value: "65" },
                { id: "lg-steps", label: "Average Daily Steps", type: "number", value: "8000" }
            ],
            calc: (inputs) => {
                const age = parseFloat(inputs["lg-age"] || "25");
                const hr = parseFloat(inputs["lg-hr"] || "65");
                const steps = parseFloat(inputs["lg-steps"] || "8000");
                let bioAge = age;
                if (hr < 60) bioAge -= 2;
                else if (hr > 75) bioAge += 3;
                if (steps > 10000) bioAge -= 3;
                else if (steps < 5000) bioAge += 2;
                const score = Math.max(40, Math.min(100, 100 - (bioAge - age) * 4));
                return `Estimated Biological Age: **${bioAge.toFixed(1)} years**.<br>Cardiovascular Longevity Score: **${score.toFixed(0)} / 100**.<br><br>*AI Coach Tip:* Aerobic fitness and step consistency significantly reduce cellular senescence. Maintain your routines!`;
            }
        },
        cognitive_forecast: {
            title: "AI Focus & Cognitive Forecast",
            desc: "Predicts focus indices and alertness profiles using muscular fatigue and sleep details.",
            inputs: [
                { id: "cf-sleep", label: "Sleep Duration (hours)", type: "number", value: "7.5" },
                { id: "cf-recovery", label: "Muscle Recovery %", type: "number", value: "80" }
            ],
            calc: (inputs) => {
                const s = parseFloat(inputs["cf-sleep"] || "7.5");
                const r = parseFloat(inputs["cf-recovery"] || "80");
                const focus = Math.max(10, Math.min(100, (s / 8.0) * 60 + (r / 100.0) * 40));
                const status = focus > 80 ? "Peak Focus Alertness" : focus > 50 ? "Balanced Performance" : "High Cognitive Fatigue";
                return `Focus Index: **${focus.toFixed(0)}%**.<br>Mental State: **${status}**.<br><br>*AI Coach Tip:* Deep sleep cycles wash toxins from brain cells. If focus is low, defer highly analytical tasks and prioritize circadian rhythm resets.`;
            }
        },
        metabolism_booster: {
            title: "AI Metabolism Booster Advisor",
            desc: "Estimates thermic food effects and baseline BMR burns to optimize calorie expenditures.",
            inputs: [
                { id: "mb-weight", label: "Body Weight (kg)", type: "number", value: "72" },
                { id: "mb-muscle", label: "Muscle Mass (kg)", type: "number", value: "56" },
                { id: "mb-protein", label: "Daily Protein Intake (g)", type: "number", value: "120" }
            ],
            calc: (inputs) => {
                const w = parseFloat(inputs["mb-weight"] || "70");
                const m = parseFloat(inputs["mb-muscle"] || "55");
                const p = parseFloat(inputs["mb-protein"] || "120");
                const tef = p * 4 * 0.25;
                const baseline = m * 28 + (w - m) * 12;
                const booster = tef + baseline;
                return `Baseline Metabolic Burn: **${baseline.toFixed(0)} kcal/day**.<br>Thermic Diet Effect Burn: **+${tef.toFixed(0)} kcal/day**.<br>Total Metabolism Index: **${booster.toFixed(0)} kcal**.<br><br>*AI Coach Tip:* Muscle tissue burns 3x more calories than fat tissue at rest. Build muscle and eat high-protein meals to raise baseline thermogenesis.`;
            }
        },
        joint_strain: {
            title: "AI Joint Strain Risk Index",
            desc: "Calculates kinetic torque pressures on knees, back, and shoulders based on warmups and form.",
            inputs: [
                { id: "js-joint", label: "Target Joint", type: "select", options: ["Knees (Squats/Lunge)", "Lower Back (Deadlift/Rows)", "Shoulders (Press/Bench)"] },
                { id: "js-weight", label: "Lifting Load Intensity (1-10)", type: "number", value: "7" },
                { id: "js-mobility", label: "Warm-up & Mobility Done", type: "select", options: ["None", "Quick Stretch", "Full Warm-up & Activation"] }
            ],
            calc: (inputs) => {
                const joint = inputs["js-joint"] || "Knees";
                const w = parseFloat(inputs["js-weight"] || "7");
                const mob = inputs["js-mobility"] || "None";
                let mobReduction = 0;
                if (mob.includes("Full")) mobReduction = 35;
                else if (mob.includes("Quick")) mobReduction = 15;
                const risk = Math.min(100, Math.max(10, (w * 10) - mobReduction));
                let desc = risk > 70 ? "Critical Strain Risk! Action advised." : risk > 40 ? "Moderate joint stress." : "Safe Load Conditions.";
                return `Predicted ${joint} Torque Strain: **${risk}%**.<br>Joint Load Hazard: **${desc}**.<br><br>*AI Coach Tip:* Heavy weights compress cartilage. Never skip dynamic mobility drills, especially for shoulder joints and hips.`;
            }
        },
        cardio_zones: {
            title: "AI Cardio Zone Optimizer",
            desc: "Calculates perfect cardio heart rate targets to maximize fats oxidized and cardiovascular recovery.",
            inputs: [
                { id: "cz-age", label: "Age (years)", type: "number", value: "26" },
                { id: "cz-rhr", label: "Resting Heart Rate (bpm)", type: "number", value: "60" }
            ],
            calc: (inputs) => {
                const age = parseFloat(inputs["cz-age"] || "25");
                const rhr = parseFloat(inputs["cz-rhr"] || "60");
                const maxHr = 220 - age;
                const hrr = maxHr - rhr;
                const z2min = Math.round(hrr * 0.6 + rhr);
                const z2max = Math.round(hrr * 0.7 + rhr);
                const z4min = Math.round(hrr * 0.8 + rhr);
                const z4max = Math.round(hrr * 0.9 + rhr);
                return `Target Heart Rate Zones (Karvonen method):<br>• Zone 2 (Aerobic Fat Loss): **${z2min} - ${z2max} bpm**<br>• Zone 4 (Anaerobic Capacity): **${z4min} - ${z4max} bpm**<br><br>*AI Coach Tip:* Zone 2 exercises build mitochondrial density and use fats as fuel. Keep 80% of cardio training in Zone 2.`;
            }
        },
        macro_cycling: {
            title: "AI Macro-Nutrient Cycling Planner",
            desc: "Tailors dietary carb and fat ratios matching daily lifting intensities.",
            inputs: [
                { id: "mc-day", label: "Training Day Intensity", type: "select", options: ["High Intensity (Heavy Lifting, Leg Day)", "Moderate Intensity (Cardio, Upper Body)", "Rest Day (Absolute Recovery)"] },
                { id: "mc-weight", label: "Body Weight (kg)", type: "number", value: "72" }
            ],
            calc: (inputs) => {
                const day = inputs["mc-day"] || "Moderate";
                const w = parseFloat(inputs["mc-weight"] || "70");
                let p = w * 2.0;
                let c, f;
                if (day.includes("High")) { c = w * 4.0; f = w * 0.8; }
                else if (day.includes("Moderate")) { c = w * 2.5; f = w * 1.0; }
                else { c = w * 1.0; f = w * 1.2; }
                const cals = p * 4 + c * 4 + f * 9;
                return `Macro Cycling Blueprint:<br>• Daily Target: **${cals.toFixed(0)} kcal**<br>• Protein: **${p.toFixed(0)}g** (constant)<br>• Carbohydrates: **${c.toFixed(0)}g**<br>• Fats: **${f.toFixed(0)}g**<br><br>*AI Coach Tip:* Carb cycling optimizes insulin sensitivity, fueling lifting sessions with glucose while driving lipolysis during rest.`;
            }
        },
        plate_composer: {
            title: "AI Diet Plate Composer",
            desc: "Visually partitions plate portions of proteins, carbs, and greens matching daily training workloads.",
            inputs: [
                { id: "pc-activity", label: "Activity Today", type: "select", options: ["Hard Strength Training", "Steady Cardio / Endurance", "Recovery Day"] }
            ],
            calc: (inputs) => {
                const act = inputs["pc-activity"] || "Recovery";
                let carbRatio, proteinRatio, vegRatio;
                if (act.includes("Hard")) { carbRatio = 40; proteinRatio = 35; vegRatio = 25; }
                else if (act.includes("Steady")) { carbRatio = 50; proteinRatio = 25; vegRatio = 25; }
                else { carbRatio = 20; proteinRatio = 40; vegRatio = 40; }
                return `Optimized Plate Partitioning:<br>• 🍚 Complex Carbs: **${carbRatio}% of plate**<br>• 🍗 Lean Protein: **${proteinRatio}% of plate**<br>• 🥦 Fibrous Greens: **${vegRatio}% of plate**<br><br>*AI Coach Tip:* Build your plate around these ratios to accelerate glycogen replenishment and support muscle repair.`;
            }
        },
        spo2_recovery: {
            title: "AI SpO2 Altitude Recovery",
            desc: "Predicts adaptation durations in hypoxic environments based on blood oxygen levels.",
            inputs: [
                { id: "sp-spo2", label: "Current SpO2 level (%)", type: "number", value: "97" },
                { id: "sp-altitude", label: "Altitude (meters)", type: "number", value: "1000" }
            ],
            calc: (inputs) => {
                const sp = parseFloat(inputs["sp-spo2"] || "98");
                const alt = parseFloat(inputs["sp-altitude"] || "1000");
                let timeHrs = 12;
                if (sp < 94) timeHrs = 48;
                else if (sp < 96) timeHrs = 24;
                if (alt > 2000) timeHrs = Math.round(timeHrs * 1.5);
                return `Estimated Altitude Adaptation: **${timeHrs} hours remaining**.<br>Target SpO2 baseline: **98-99%**.<br><br>*AI Coach Tip:* Altitude decreases arterial oxygen pressure. Rest and stay hydrated to assist hemoglobin oxygenation.`;
            }
        },
        energy_split: {
            title: "AI Aerobic vs Anaerobic Split",
            desc: "Calculates the metabolic percentage split of lipids vs glycogen burned during exercise.",
            inputs: [
                { id: "es-dur", label: "Exercise Duration (min)", type: "number", value: "45" },
                { id: "es-intensity", label: "Average Effort (1-10)", type: "number", value: "7" }
            ],
            calc: (inputs) => {
                const dur = parseFloat(inputs["es-dur"] || "45");
                const intense = parseFloat(inputs["es-intensity"] || "7");
                let anaerobic = intense * 10;
                if (dur > 60) anaerobic = Math.max(5, anaerobic * 0.5);
                const aerobic = 100 - anaerobic;
                return `Workout Energy Metabolic Source Split:<br>• Aerobic (Lipid / Glycogen Burn): **${aerobic}%**<br>• Anaerobic (Phosphagen / Lactate): **${anaerobic}%**<br><br>*AI Coach Tip:* Training above Zone 4 forces anaerobic glycogen split, which creates lactate fatigue. Maintain Zone 2 to burn lipids.`;
            }
        },
        consistency_predictor: {
            title: "AI Consistency Predictor",
            desc: "Analyzes training frequency and motivation trends to predict goal consistency ratios.",
            inputs: [
                { id: "cp-history", label: "Days Trained (Past 2 Weeks)", type: "number", value: "8" },
                { id: "cp-motivation", label: "Motivation Level (1-10)", type: "number", value: "8" }
            ],
            calc: (inputs) => {
                const hist = parseFloat(inputs["cp-history"] || "8");
                const mot = parseFloat(inputs["cp-motivation"] || "8");
                const prob = Math.min(99, Math.max(5, (hist / 14.0) * 80 + (mot * 2.0)));
                return `Predicted Consistency Probability next week: **${prob.toFixed(0)}%**.<br><br>*AI Coach Tip:* Habits beat motivation. Focus on packing your gym bag the night before and booking training slots to maintain consistency.`;
            }
        }
    };
    
    // Bind calculator card clicks
    aiToolCards.forEach(card => {
        card.addEventListener('click', () => {
            const toolKey = card.dataset.tool;
            const details = toolDetails[toolKey];
            if (!details) return;
            
            currentSelectedTool = toolKey;
            aiHubTitle.textContent = details.title;
            aiHubDesc.textContent = details.desc;
            
            // Build dynamic inputs
            aiHubInputs.innerHTML = '';
            details.inputs.forEach(inp => {
                const wrap = document.createElement('div');
                wrap.style.display = 'flex';
                wrap.style.flexDirection = 'column';
                wrap.style.gap = '4px';
                
                const lbl = document.createElement('label');
                lbl.textContent = inp.label;
                lbl.style.fontSize = '10px';
                lbl.style.fontWeight = 'bold';
                lbl.style.color = 'rgba(255,255,255,0.7)';
                
                let field;
                if (inp.type === 'select') {
                    field = document.createElement('select');
                    field.id = inp.id;
                    field.className = 'glass-select';
                    field.style.width = '100%';
                    field.style.padding = '8px';
                    field.style.fontSize = '11px';
                    field.style.borderRadius = '8px';
                    field.style.background = 'rgba(255,255,255,0.03)';
                    field.style.color = 'white';
                    field.style.border = '1px solid var(--border-glass)';
                    field.style.outline = 'none';
                    
                    inp.options.forEach(opt => {
                        const o = document.createElement('option');
                        o.value = opt;
                        o.textContent = opt;
                        o.style.background = '#131429';
                        o.style.color = 'white';
                        field.appendChild(o);
                    });
                } else {
                    field = document.createElement('input');
                    field.id = inp.id;
                    field.type = inp.type;
                    field.value = inp.value;
                    field.style.width = '100%';
                    field.style.padding = '8px';
                    field.style.fontSize = '11px';
                    field.style.borderRadius = '8px';
                    field.style.background = 'rgba(255,255,255,0.03)';
                    field.style.color = 'white';
                    field.style.border = '1px solid var(--border-glass)';
                    field.style.outline = 'none';
                }
                
                wrap.appendChild(lbl);
                wrap.appendChild(field);
                aiHubInputs.appendChild(wrap);
            });
            
            // Hide result initially
            aiHubResults.classList.add('hidden');
            
            // Open modal
            aiHubModal.classList.remove('hidden');
            modalOverlay.classList.remove('hidden');
        });
    });
    
    // Bind calculator button click inside modal
    const btnCalculate = document.getElementById('btn-ai-hub-calculate');
    if (btnCalculate) {
        btnCalculate.addEventListener('click', () => {
            const details = toolDetails[currentSelectedTool];
            if (!details) return;
            
            // Gather input values
            const inputsVal = {};
            details.inputs.forEach(inp => {
                const el = document.getElementById(inp.id);
                inputsVal[inp.id] = el ? el.value : '';
            });
            
            // Run calculation
            const resultHtml = details.calc(inputsVal);
            
            aiHubResultText.innerHTML = resultHtml;
            aiHubResults.classList.remove('hidden');
            
            // Reward XP and notify!
            state.profile.xp += 50;
            updateDashboardUI();
            
            showNotchNotification(`📊 ${details.title} complete! Gained +50 XP.`);
        });
    }

    // Close button inside AI Hub dynamic calculator modal
    const btnCloseAiHub = document.getElementById('btn-close-ai-hub');
    if (btnCloseAiHub) {
        btnCloseAiHub.addEventListener('click', () => {
            aiHubModal.classList.add('hidden');
            modalOverlay.classList.add('hidden');
        });
    }

    // Body Stats Update handlers
    const btnUpdateStatsBottom = document.getElementById('btn-update-stats-bottom');
    const modalUpdateStats = document.getElementById('modal-update-stats-tool');
    const btnCloseUpdateStats = document.getElementById('btn-close-update-stats');
    const btnConfirmUpdateStats = document.getElementById('btn-confirm-update-stats');
    
    if (btnUpdateStatsBottom && modalUpdateStats) {
        btnUpdateStatsBottom.addEventListener('click', () => {
            const weightVal = parseFloat(state.bodyStats[0]?.weight) || 72.5;
            const fatVal = parseFloat(state.bodyStats[0]?.fat) || 18.5;
            const muscleVal = parseFloat(state.bodyStats[0]?.muscle) || 56.3;
            
            document.getElementById('input-stat-weight').value = weightVal;
            document.getElementById('input-stat-fat').value = fatVal;
            document.getElementById('input-stat-muscle').value = muscleVal;
            
            modalUpdateStats.classList.remove('hidden');
            modalOverlay.classList.remove('hidden');
        });
    }
    
    if (btnCloseUpdateStats) {
        btnCloseUpdateStats.addEventListener('click', () => {
            modalUpdateStats.classList.add('hidden');
            modalOverlay.classList.add('hidden');
        });
    }
    
    if (btnConfirmUpdateStats) {
        btnConfirmUpdateStats.addEventListener('click', () => {
            const wInput = parseFloat(document.getElementById('input-stat-weight').value) || 72.5;
            const hInput = parseFloat(document.getElementById('input-stat-height').value) || 175;
            const fInput = parseFloat(document.getElementById('input-stat-fat').value) || 18.5;
            const mInput = parseFloat(document.getElementById('input-stat-muscle').value) || 56.3;
            
            const dateOptions = { day: 'numeric', month: 'short', year: 'numeric' };
            const todayStr = new Date().toLocaleDateString('en-US', dateOptions);
            
            state.bodyStats.unshift({
                date: todayStr,
                weight: wInput.toFixed(1) + ' kg',
                fat: fInput.toFixed(1) + '%',
                muscle: mInput.toFixed(1) + ' kg'
            });
            
            // Calculate BMI
            const bmi = wInput / ((hInput / 100) * (hInput / 100));
            const bmiTitle = document.querySelector('.bmi-title');
            if (bmiTitle) bmiTitle.textContent = bmi.toFixed(1);
            
            const bmiBadge = document.querySelector('.bmi-badge');
            let badgeText = 'Normal';
            if (bmiBadge) {
                bmiBadge.className = 'bmi-badge';
                if (bmi < 18.5) {
                    bmiBadge.classList.add('orange');
                    badgeText = 'Underweight';
                } else if (bmi >= 18.5 && bmi < 25.0) {
                    bmiBadge.classList.add('green');
                    badgeText = 'Normal';
                } else if (bmi >= 25.0 && bmi < 30.0) {
                    bmiBadge.classList.add('purple');
                    badgeText = 'Overweight';
                } else {
                    bmiBadge.classList.add('red');
                    badgeText = 'Obese';
                }
                bmiBadge.textContent = badgeText;
            }
            
            // Update 4 overview stats boxes
            const numSpans = document.querySelectorAll('.stats-grid .s-num span:first-child');
            if (numSpans.length >= 4) {
                numSpans[0].textContent = wInput.toFixed(1);
                numSpans[1].textContent = hInput;
                numSpans[2].textContent = fInput.toFixed(1);
                numSpans[3].textContent = mInput.toFixed(1);
            }
            
            renderBodyStatsHistory();
            saveStateToLocalStorage();
            
            modalUpdateStats.classList.add('hidden');
            modalOverlay.classList.add('hidden');
            
            showNotchNotification(`📈 Stats saved! BMI: ${bmi.toFixed(1)} (${badgeText})`);
        });
    }

    // Close overlays support for all bottom sheet modals
    modalOverlay.addEventListener('click', () => {
        aiHubModal.classList.add('hidden');
        if (modalUpdateStats) modalUpdateStats.classList.add('hidden');
        const modalAiMeals = document.getElementById('modal-ai-meals-tool');
        if (modalAiMeals) modalAiMeals.classList.add('hidden');
        const pdfModal = document.getElementById('pdf-modal');
        if (pdfModal) pdfModal.classList.add('hidden');
        modalOverlay.classList.add('hidden');
    });

    // AI Coach Advisor chatbot messenger thread
    const coachHistory = document.getElementById('chat-coach-history');
    const sendCoachMessage = (msgText) => {
        if (!msgText.trim()) return;

        const userBubble = document.createElement('div');
        userBubble.className = 'chat-bubble user';
        userBubble.textContent = msgText;
        coachHistory.appendChild(userBubble);
        
        document.getElementById('input-chat-coach').value = '';
        coachHistory.scrollTop = coachHistory.scrollHeight;

        setTimeout(() => {
            const aiBubble = document.createElement('div');
            aiBubble.className = 'chat-bubble ai';
            
            let aiText = '';
            if (msgText.toLowerCase().includes('weight loss') || msgText.toLowerCase().includes('fat')) {
                aiText = '🤖 AI Advice: For fat loss, aim for a deficit target calorie intake of 1,740 kcal/day. Pair this with 30 min HIIT cardio and 10 min flexibility stretching. Complex fiber carbs sustains satiating balances!';
            } else if (msgText.toLowerCase().includes('strength') || msgText.toLowerCase().includes('muscle')) {
                aiText = '🤖 AI Advice: For muscle hypertrophy, target a surplus intake of 2,460 kcal/day. Pair this with strength resistance push/pull sessions 4 times a week, ensuring 1.6g to 2g protein intake/kg!';
            } else if (msgText.toLowerCase().includes('calorie')) {
                aiText = `🤖 AI Advice: Based on your current weight, your daily calorie limit is ${state.profile.dailyCalorieGoal} kcal. Keeping within 15% deficits optimizes fat burning while preserving muscle!`;
            } else {
                aiText = '🤖 AI Advice: Consistency is key. Logging your metrics, walking daily, and drinking 3L water today will keep you on track for your milestones!';
            }

            aiBubble.textContent = aiText;
            coachHistory.appendChild(aiBubble);
            coachHistory.scrollTop = coachHistory.scrollHeight;
        }, 1000);
    };

    document.getElementById('btn-chat-coach-send').addEventListener('click', () => {
        const inputVal = document.getElementById('input-chat-coach').value;
        sendCoachMessage(inputVal);
    });

    document.getElementById('input-chat-coach').addEventListener('keypress', (e) => {
        if (e.key === 'Enter') {
            const inputVal = document.getElementById('input-chat-coach').value;
            sendCoachMessage(inputVal);
        }
    });

    const promptChips = document.querySelectorAll('.chatbot-card-smart .prompt-chip');
    promptChips.forEach(chip => {
        chip.addEventListener('click', () => {
            const promptVal = chip.dataset.prompt;
            sendCoachMessage(promptVal);
        });
    });

    // Close AI Meals Scanner modal
    const btnCloseAiMeals = document.getElementById('btn-close-ai-meals');
    if (btnCloseAiMeals) {
        btnCloseAiMeals.addEventListener('click', () => {
            const modal = document.getElementById('modal-ai-meals-tool');
            if (modal) modal.classList.add('hidden');
            const overlay = document.getElementById('modal-overlay-bg');
            if (overlay) overlay.classList.add('hidden');
        });
    }



    // Body Stats tabs Overview vs History
    document.getElementById('tab-stats-overview').addEventListener('click', () => {
        document.getElementById('tab-stats-overview').classList.add('active');
        document.getElementById('tab-stats-history').classList.remove('active');
        document.getElementById('body-stats-overview-view').classList.remove('hidden');
        document.getElementById('body-stats-history-view').classList.add('hidden');
    });

    document.getElementById('tab-stats-history').addEventListener('click', () => {
        document.getElementById('tab-stats-history').classList.add('active');
        document.getElementById('tab-stats-overview').classList.remove('active');
        document.getElementById('body-stats-history-view').classList.remove('hidden');
        document.getElementById('body-stats-overview-view').classList.add('hidden');
    });

    // Logout
    document.getElementById('profile-logout').addEventListener('click', () => {
        transitionScreen('screen-profile', 'screen-auth');
    });

    // ========================================================
    // NEW SETTINGS SUB-SCREENS INTERACTIVE BINDINGS
    // ========================================================

    // 1. Calendar Screen Navigation
    const headerCalBtn = document.getElementById('btn-dashboard-calendar-header');
    if (headerCalBtn) {
        headerCalBtn.addEventListener('click', () => {
            generateCalendarDays(4, 2026); // May 2026
            transitionScreen('screen-home', 'screen-calendar');
        });
    }
    const backCalBtn = document.getElementById('back-calendar');
    if (backCalBtn) {
        backCalBtn.addEventListener('click', () => {
            transitionScreen('screen-calendar', 'screen-home');
        });
    }

    // 2. My Goals Screen Navigation
    const btnSetGoals = document.getElementById('set-goals');
    if (btnSetGoals) {
        btnSetGoals.addEventListener('click', () => {
            document.getElementById('goals-steps-val').textContent = state.profile.dailyStepGoal;
            document.getElementById('goals-calories-val').textContent = state.profile.dailyCalorieGoal;
            document.getElementById('goals-water-val').textContent = state.profile.dailyWaterGoalMl;
            transitionScreen('screen-profile', 'screen-my-goals');
        });
    }
    const backGoalsBtn = document.getElementById('back-my-goals');
    if (backGoalsBtn) {
        backGoalsBtn.addEventListener('click', () => {
            transitionScreen('screen-my-goals', 'screen-profile');
        });
    }

    // Goals Steppers
    document.getElementById('btn-gsteps-minus').addEventListener('click', () => {
        let val = parseInt(document.getElementById('goals-steps-val').textContent);
        if (val > 1000) val -= 1000;
        document.getElementById('goals-steps-val').textContent = val;
    });
    document.getElementById('btn-gsteps-plus').addEventListener('click', () => {
        let val = parseInt(document.getElementById('goals-steps-val').textContent);
        val += 1000;
        document.getElementById('goals-steps-val').textContent = val;
    });

    document.getElementById('btn-gcalories-minus').addEventListener('click', () => {
        let val = parseInt(document.getElementById('goals-calories-val').textContent);
        if (val > 500) val -= 100;
        document.getElementById('goals-calories-val').textContent = val;
    });
    document.getElementById('btn-gcalories-plus').addEventListener('click', () => {
        let val = parseInt(document.getElementById('goals-calories-val').textContent);
        val += 100;
        document.getElementById('goals-calories-val').textContent = val;
    });

    document.getElementById('btn-gwater-minus').addEventListener('click', () => {
        let val = parseInt(document.getElementById('goals-water-val').textContent);
        if (val > 500) val -= 250;
        document.getElementById('goals-water-val').textContent = val;
    });
    document.getElementById('btn-gwater-plus').addEventListener('click', () => {
        let val = parseInt(document.getElementById('goals-water-val').textContent);
        val += 250;
        document.getElementById('goals-water-val').textContent = val;
    });

    document.getElementById('btn-save-goals').addEventListener('click', () => {
        state.profile.dailyStepGoal = parseInt(document.getElementById('goals-steps-val').textContent);
        state.profile.dailyCalorieGoal = parseInt(document.getElementById('goals-calories-val').textContent);
        state.profile.dailyWaterGoalMl = parseInt(document.getElementById('goals-water-val').textContent);
        
        updateDashboardUI();
        transitionScreen('screen-my-goals', 'screen-profile');
        alert('🎯 Success: Goals updated successfully!');
    });

    // 3. Reminders Screen Navigation
    const btnSetReminders = document.getElementById('set-reminders');
    if (btnSetReminders) {
        btnSetReminders.addEventListener('click', () => {
            document.getElementById('toggle-remind-water').checked = state.profile.remindersEnabled;
            document.getElementById('toggle-remind-workout').checked = state.profile.remindersEnabled;
            document.getElementById('select-remind-water-hours').value = state.profile.reminderWaterHours;
            document.getElementById('input-remind-workout-time').value = state.profile.reminderWorkoutTime;
            transitionScreen('screen-profile', 'screen-reminders');
        });
    }
    const backRemindersBtn = document.getElementById('back-reminders');
    if (backRemindersBtn) {
        backRemindersBtn.addEventListener('click', () => {
            transitionScreen('screen-reminders', 'screen-profile');
        });
    }

    document.getElementById('btn-save-reminders').addEventListener('click', () => {
        state.profile.remindersEnabled = document.getElementById('toggle-remind-water').checked;
        state.profile.reminderWaterHours = parseInt(document.getElementById('select-remind-water-hours').value);
        state.profile.reminderWorkoutTime = document.getElementById('input-remind-workout-time').value;
        
        transitionScreen('screen-reminders', 'screen-profile');
        showNotchNotification(`🔔 Reminders set! Hydration: every ${state.profile.reminderWaterHours}h. Workout: ${state.profile.reminderWorkoutTime}`);
    });

    // 4. Achievements Screen Navigation
    const btnSetAchievements = document.getElementById('set-achievements');
    if (btnSetAchievements) {
        btnSetAchievements.addEventListener('click', () => {
            renderAchievementsDeck();
            transitionScreen('screen-profile', 'screen-achievements-screen');
        });
    }
    const backAchievementsBtn = document.getElementById('back-achievements-screen');
    if (backAchievementsBtn) {
        backAchievementsBtn.addEventListener('click', () => {
            transitionScreen('screen-achievements-screen', 'screen-profile');
        });
    }

    // 5. Statistics Screen Navigation
    const btnSetStatistics = document.getElementById('set-statistics');
    if (btnSetStatistics) {
        btnSetStatistics.addEventListener('click', () => {
            // Compute stats
            let totalSteps = state.today.steps;
            let totalCalories = state.today.caloriesBurned;
            let totalMinutes = state.today.workoutDuration;

            state.workouts.forEach(w => {
                totalMinutes += w.durationMinutes;
                totalCalories += w.caloriesBurned;
            });
            state.workouts.forEach(w => {
                if (w.category === 'Running') {
                    totalSteps += (w.durationMinutes * 130);
                }
            });

            document.getElementById('stat-screen-steps').textContent = totalSteps.toLocaleString() + ' Steps';
            document.getElementById('stat-screen-calories').textContent = totalCalories.toLocaleString() + ' kcal';
            document.getElementById('stat-screen-duration').textContent = totalMinutes.toLocaleString() + ' Minutes';
            
            transitionScreen('screen-profile', 'screen-statistics-screen');
        });
    }
    const backStatsBtn = document.getElementById('back-statistics-screen');
    if (backStatsBtn) {
        backStatsBtn.addEventListener('click', () => {
            transitionScreen('screen-statistics-screen', 'screen-profile');
        });
    }

    // 6. Share QR Profile Screen Navigation
    const btnShareProfile = document.getElementById('btn-share-profile');
    if (btnShareProfile) {
        btnShareProfile.addEventListener('click', () => {
            transitionScreen('screen-profile', 'screen-share-profile-screen');
        });
    }
    const backShareProfileBtn = document.getElementById('back-share-profile-screen');
    if (backShareProfileBtn) {
        backShareProfileBtn.addEventListener('click', () => {
            transitionScreen('screen-share-profile-screen', 'screen-profile');
        });
    }

    // 7. Light / Dark Mode Toggle switch logic
    const darkModeToggle = document.getElementById('toggle-darkmode-profile');
    if (darkModeToggle) {
        darkModeToggle.addEventListener('change', (e) => {
            state.profile.darkMode = e.target.checked;
            if (state.profile.darkMode) {
                document.body.classList.remove('light-theme');
            } else {
                document.body.classList.add('light-theme');
            }
        });
    }

    // 8. Inline Profile Name Editing Event Listeners
    const btnEditName = document.getElementById('btn-edit-name');
    const profileNameText = document.getElementById('profile-name-text');
    const inputProfileName = document.getElementById('input-profile-name');

    if (btnEditName && profileNameText && inputProfileName) {
        const startEdit = () => {
            profileNameText.style.display = 'none';
            btnEditName.style.display = 'none';
            inputProfileName.style.display = 'inline-block';
            inputProfileName.classList.remove('hidden');
            inputProfileName.focus();
            inputProfileName.select();
        };

        const finishEdit = () => {
            const newName = inputProfileName.value.trim();
            if (newName) {
                state.profile.name = newName;
                localStorage.setItem('fitlife_profile_name', newName);
                syncProfileNameUI();
            }
            profileNameText.style.display = 'block';
            btnEditName.style.display = 'inline-block';
            inputProfileName.style.display = 'none';
            inputProfileName.classList.add('hidden');
        };

        btnEditName.addEventListener('click', startEdit);
        profileNameText.addEventListener('click', startEdit);

        inputProfileName.addEventListener('blur', finishEdit);
        inputProfileName.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') {
                finishEdit();
            }
        });
    }
}

function addWaterMl(amountMl) {
    const timeStr = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    state.waterLogs.unshift({ time: timeStr, amountMl: amountMl });
    state.today.waterIntakeMl += amountMl;
    
    renderWaterLogsList();
    updateDashboardUI();
    saveStateToLocalStorage();
    showNotchNotification(`💧 Hydration logged: +${amountMl}ml (Total: ${(state.today.waterIntakeMl/1000).toFixed(1)}L)`);
}

// Custom Visual Calendar Generator for May 2026 (Header Screen)
function generateCalendarDays(monthIdx, yearVal) {
    const grid = document.getElementById('grid-calendar-days');
    if (!grid) return;
    grid.innerHTML = '';

    for (let i = 0; i < 5; i++) {
        const emptyCell = document.createElement('span');
        emptyCell.className = 'empty';
        grid.appendChild(emptyCell);
    }

    for (let d = 1; d <= 31; d++) {
        const dayCell = document.createElement('span');
        dayCell.textContent = d;

        const dateStr = `2026-05-${d < 10 ? '0' + d : d}`;
        const hasLogs = state.workouts.some(w => w.date === dateStr);
        if (hasLogs) {
            dayCell.classList.add('has-log');
        }

        if (d === 28) {
            dayCell.classList.add('active');
            renderSelectedDateWorkouts(dateStr);
        }

        dayCell.addEventListener('click', () => {
            document.querySelectorAll('.calendar-days-grid.days span').forEach(c => c.classList.remove('active'));
            dayCell.classList.add('active');
            
            document.getElementById('text-selected-date-logs').textContent = `Workouts Logged on May ${d}`;
            renderSelectedDateWorkouts(dateStr);
        });

        grid.appendChild(dayCell);
    }
}

function renderSelectedDateWorkouts(dateStr) {
    const logsContainer = document.getElementById('list-calendar-day-logs');
    if (!logsContainer) return;
    logsContainer.innerHTML = '';

    const dayWorkouts = state.workouts.filter(w => w.date === dateStr);
    
    if (dayWorkouts.length === 0) {
        logsContainer.innerHTML = `<div style="text-align:center; padding:20px; color:var(--text-secondary); font-size:12px;" class="glass-card">No workouts logged on this day.</div>`;
        return;
    }

    dayWorkouts.forEach(w => {
        const card = document.createElement('div');
        card.className = 'glass-card workout-log-card';
        card.style.marginBottom = '10px';
        
        let emoji = '⭐';
        if (w.category === 'Running') emoji = '🏃';
        else if (w.category === 'Yoga') emoji = '🧘';
        else if (w.category === 'Gym') emoji = '🏋️';
        else if (w.category === 'Cycling') emoji = '🚴';

        card.innerHTML = `
            <div class="w-left">
                <div class="w-avatar">${emoji}</div>
                <div class="w-details">
                    <span class="w-name">${w.name}</span>
                    <span class="w-info">${w.durationMinutes} min • ${w.caloriesBurned} kcal</span>
                </div>
            </div>
            <span class="w-chevron">›</span>
        `;
        card.addEventListener('click', () => showWorkoutDetails(w));
        logsContainer.appendChild(card);
    });
}

// Progress screen month-wise visual workout calendar
function generateProgCalendarDays(monthIdx, yearVal) {
    const grid = document.getElementById('grid-prog-calendar-days');
    if (!grid) return;
    grid.innerHTML = '';

    const firstDay = new Date(yearVal, monthIdx, 1).getDay();
    const daysInMonth = new Date(yearVal, monthIdx + 1, 0).getDate();

    for (let i = 0; i < firstDay; i++) {
        const emptyCell = document.createElement('span');
        emptyCell.className = 'empty';
        grid.appendChild(emptyCell);
    }

    for (let d = 1; d <= daysInMonth; d++) {
        const dayCell = document.createElement('span');
        dayCell.textContent = d;

        const dateStr = `${yearVal}-${(monthIdx + 1) < 10 ? '0' + (monthIdx + 1) : (monthIdx + 1)}-${d < 10 ? '0' + d : d}`;
        const hasLogs = state.workouts.some(w => w.date === dateStr);
        if (hasLogs) {
            dayCell.classList.add('has-log');
        }

        if (d === 28 && monthIdx === 4 && yearVal === 2026) {
            dayCell.classList.add('active');
            renderProgSelectedDateWorkouts(dateStr);
        }

        dayCell.addEventListener('click', () => {
            document.querySelectorAll('#grid-prog-calendar-days span').forEach(c => c.classList.remove('active'));
            dayCell.classList.add('active');
            
            const monthNames = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
            document.getElementById('text-prog-selected-date-logs').textContent = `Workouts Logged on ${monthNames[monthIdx]} ${d}`;
            renderProgSelectedDateWorkouts(dateStr);
        });

        grid.appendChild(dayCell);
    }
}

function renderProgSelectedDateWorkouts(dateStr) {
    const logsContainer = document.getElementById('list-prog-calendar-day-logs');
    if (!logsContainer) return;
    logsContainer.innerHTML = '';

    const dayWorkouts = state.workouts.filter(w => w.date === dateStr);
    
    if (dayWorkouts.length === 0) {
        logsContainer.innerHTML = `<div style="text-align:center; padding:20px; color:var(--text-secondary); font-size:12px;" class="glass-card">No workouts logged on this day.</div>`;
        return;
    }

    dayWorkouts.forEach(w => {
        const card = document.createElement('div');
        card.className = 'glass-card workout-log-card';
        card.style.marginBottom = '10px';
        
        let emoji = '⭐';
        if (w.category === 'Running') emoji = '🏃';
        else if (w.category === 'Yoga') emoji = '🧘';
        else if (w.category === 'Gym') emoji = '🏋️';
        else if (w.category === 'Cycling') emoji = '🚴';

        card.innerHTML = `
            <div class="w-left">
                <div class="w-avatar">${emoji}</div>
                <div class="w-details">
                    <span class="w-name">${w.name}</span>
                    <span class="w-info">${w.durationMinutes} min • ${w.caloriesBurned} kcal</span>
                </div>
            </div>
            <span class="w-chevron">›</span>
        `;
        card.addEventListener('click', () => showWorkoutDetails(w));
        logsContainer.appendChild(card);
    });
}

function updateProgCalHeader() {
    const monthNames = ["JANUARY", "FEBRUARY", "MARCH", "APRIL", "MAY", "JUNE", "JULY", "AUGUST", "SEPTEMBER", "OCTOBER", "NOVEMBER", "DECEMBER"];
    document.getElementById('text-prog-cal-month-title').textContent = `${monthNames[progCalMonthIdx]} ${progCalYearVal}`;
}

// Achievements Deck Generator
function renderAchievementsDeck() {
    const deck = document.getElementById('grid-achievements-cards');
    if (!deck) return;
    deck.innerHTML = '';

    const badgeData = [
        { key: 'First Workout', title: 'First Workout', desc: 'Logged your first workout session.', icon: '🏋️' },
        { key: 'Hydration Hero', title: 'Hydration Hero', desc: 'Reached daily water target.', icon: '💧' },
        { key: 'Step Master', title: 'Step Master', desc: 'Completed a 10,000 steps day.', icon: '👣' },
        { key: '5-Day Streak', title: 'Streak Master', desc: 'Maintained active 5-day streak.', icon: '⚡' },
        { key: 'Workout Beast', title: 'Workout Beast', desc: 'Logged 5 or more workouts.', icon: '🔥' }
    ];

    // Compute achievements unlocked dynamically
    const unlocked = [];
    if (state.workouts.length >= 1) unlocked.push('First Workout');
    if (state.today.waterIntakeMl >= state.profile.dailyWaterGoalMl) unlocked.push('Hydration Hero');
    if (state.today.steps >= state.profile.dailyStepGoal) unlocked.push('Step Master');
    if (state.profile.streakDays >= 5) unlocked.push('5-Day Streak');
    if (state.workouts.length >= 5) unlocked.push('Workout Beast');

    // Update state and XP score
    state.profile.achievements = unlocked;
    state.profile.xp = unlocked.length * 50;
    document.getElementById('ach-screen-xp').textContent = `XP: ${state.profile.xp}`;

    badgeData.forEach(badge => {
        const isUnlocked = unlocked.includes(badge.key);
        const card = document.createElement('div');
        card.className = `badge-card glass-card ${isUnlocked ? 'unlocked' : ''}`;
        
        card.innerHTML = `
            <div class="icon">${badge.icon}</div>
            <span class="title">${badge.title}</span>
            <p style="font-size:8px; color:var(--text-secondary); line-height:1.2; height:24px; overflow:hidden; margin-top:2px;">${badge.desc}</p>
            <span class="points" style="${isUnlocked ? '' : 'color:var(--text-secondary); background:rgba(255,255,255,0.05);'}">${isUnlocked ? 'Unlocked' : 'Locked'}</span>
        `;
        deck.appendChild(card);
    });
}
