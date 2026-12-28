import QtQuick
import QtTest
import "../overlay/pet" as Overlay

TestCase {
    name: "Overlay"
    when: windowShown
    visible: true
    width: 100
    height: 150

    Overlay.PetSprite { id: pet; napDelay: 100; hoverDelay: 50 }

    function test_moods() {
        pet.napDelay = 90000
        pet.breakDelay = 70
        tryVerify(() => ["coffee", "think"].includes(pet.moodName))
        pet.breakDelay = 30000
        pet.available = false
        compare(pet.moodName, "")
        verify(!pet.preview("coffee"))
        pet.workDelay = 180
        pet.working = true
        tryCompare(pet, "moodName", "typing")
        tryCompare(pet, "moodName", "think")
        pet.working = false
        pet.available = true
        verify(pet.preview("coffee"))
        tryCompare(pet, "moodName", "", 3000)
        verify(pet.preview("think"))
        pet.wave()
        compare(pet.moodName, "")
        pet.reduceMotion = true
        verify(!pet.preview("typing"))
        pet.reduceMotion = false
        pet.napDelay = 100
    }

    function test_music() {
        verify(pet.preview("dance"))
        tryCompare(pet, "beat", 1, 500)
        tryCompare(pet, "beat", 3, 500)
        tryCompare(pet, "beat", 2, 500)
        verify(pet.dancing)
        pet.dancePreview = false
        pet.music = true
        pet.night = true
        wait(180)
        verify(pet.listening && !pet.yawning)
        verify(pet.dancing)
        pet.pulse(500)
        compare(pet.pulseLength, 500)
        wait(200)
        verify(pet.danceTime > 300)
        tryCompare(pet, "pulseLength", 0, 2300)
        pet.available = false
        compare(pet.noteCount, 2)
        pet.working = true
        compare(pet.noteCount, 2)
        pet.working = false
        pet.celebrate()
        compare(pet.noteCount, 2)
        pet.reduceMotion = true
        compare(pet.noteCount, 0)
        pet.reduceMotion = false
        compare(pet.noteCount, 2)
        pet.playing = false
        compare(pet.noteCount, 0)
        pet.playing = true
        pet.available = true
        pet.music = false
        compare(pet.noteCount, 0)
        tryCompare(pet, "yawning", true)
        pet.music = true
        verify(pet.listening && !pet.yawning)
        verify(pet.dancing)
        pet.night = false
        pet.music = false
    }

    function test_rest() {
        tryCompare(pet, "yawning", true)
        tryCompare(pet, "yawnFrame", 2)
        tryCompare(pet, "sleeping", true)
        pet.hovered = true
        verify(!pet.sleeping)
        tryVerify(() => pet.affection < 1)
        pet.working = true
        compare(pet.affection, 1)
        pet.hovered = false
        wait(180)
        verify(!pet.sleeping)
        pet.working = false
        tryCompare(pet, "sleeping", true)
        pet.available = false
        verify(!pet.sleeping)
        pet.celebrate()
        compare(pet.sequenceIndex, 2)
        pet.reduceMotion = true
        pet.available = true
        pet.hovered = true
        wait(140)
        compare(pet.affection, 1)
        compare(pet.sequenceIndex, 0)
        pet.hovered = false
        wait(150)
        verify(!pet.sleeping)
    }
}
