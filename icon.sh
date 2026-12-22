#!/bin/bash
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/mipmap-anydpi-v26

cat << 'EOF' > app/src/main/res/drawable/ic_olivia_bg.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://android.com"
    xmlns:aapt="http://android.com"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:pathData="M0,0h108v108h-108z">
        <aapt:attr name="android:fillColor">
            <gradient android:startX="0" android:startY="0" android:endX="108" android:endY="108" android:type="linear">
                <item android:offset="0" android:color="#FF2B313A"/>
                <item android:offset="0.5" android:color="#FF15181E"/>
                <item android:offset="1" android:color="#FF090B0E"/>
            </gradient>
        </aapt:attr>
    </path>
    <path android:pathData="M0,0h108v4h-108z" android:fillColor="#FF00E5FF"/>
    <path android:pathData="M0,104h108v4h-108z" android:fillColor="#FF00E676"/>
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_olivia_fg.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://android.com"
    xmlns:aapt="http://android.com"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <!-- Cincin LED Neon Luar -->
    <path android:pathData="M54,19 A35,35 0 1,1 53.9,19 Z" android:strokeWidth="3.5" android:fillColor="#00000000">
        <aapt:attr name="android:strokeColor">
            <gradient android:startX="22" android:startY="22" android:endX="86" android:endY="86" android:type="linear">
                <item android:offset="0" android:color="#FF00E676"/>
                <item android:offset="0.5" android:color="#FF00E5FF"/>
                <item android:offset="1" android:color="#FFFFAB00"/>
            </gradient>
        </aapt:attr>
    </path>
    <!-- Badan Kenop Perak 3D -->
    <path android:pathData="M54,25 A29,29 0 1,1 53.9,25 Z" android:strokeWidth="1.5" android:strokeColor="#FF0F172A">
        <aapt:attr name="android:fillColor">
            <gradient android:startX="28" android:startY="28" android:endX="80" android:endY="80" android:type="linear">
                <item android:offset="0" android:color="#FFF8FAFC"/>
                <item android:offset="0.45" android:color="#FF94A3B8"/>
                <item android:offset="0.8" android:color="#FF334155"/>
                <item android:offset="1" android:color="#FFCBD5E1"/>
            </gradient>
        </aapt:attr>
    </path>
    <!-- Permukaan Tengah Kenop -->
    <path android:pathData="M54,32 A22,22 0 1,1 53.9,32 Z">
        <aapt:attr name="android:fillColor">
            <gradient android:centerX="54" android:centerY="54" android:gradientRadius="22" android:type="radial">
                <item android:offset="0" android:color="#FF475569"/>
                <item android:offset="1" android:color="#FF1E293B"/>
            </gradient>
        </aapt:attr>
    </path>
    <!-- Jarum Indikator Putih Menyala -->
    <path android:pathData="M54,27 L54,40" android:strokeWidth="3.2" android:strokeColor="#FFFFFFFF" android:strokeLineCap="round"/>
    <path android:pathData="M54,27 L54,34" android:strokeWidth="1.6" android:strokeColor="#FF00E676" android:strokeLineCap="round"/>
</vector>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://android.com">
    <background android:drawable="@drawable/ic_olivia_bg"/>
    <foreground android:drawable="@drawable/ic_olivia_fg"/>
</adaptive-icon>
EOF

cp app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml
