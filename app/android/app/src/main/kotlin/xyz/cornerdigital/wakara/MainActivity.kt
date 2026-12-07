package xyz.cornerdigital.wakara

import com.ryanheise.audioservice.AudioServiceActivity

// AudioServiceActivity shares the Flutter engine with the sleep sounds media
// service, so sounds keep playing (and stay controllable) with the screen off.
class MainActivity : AudioServiceActivity()
