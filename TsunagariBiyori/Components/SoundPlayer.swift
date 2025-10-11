//
//  SoundPlayer.swift
//  TsunagariBiyori
//
//  Created by 深野真人 on 2025/10/11.
//
import AVFoundation

class SoundPlayer {
    static var audioPlayer: AVAudioPlayer?

    static func playSound(named fileName: String) {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("音声ファイルが見つかりません: \(fileName).mp3")
            return
        }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
        } catch {
            print("音声の再生に失敗しました: \(error)")
        }
    }
}
