package com.teddyburgonde.wav_cutter.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import com.teddyburgonde.wav_cutter.service.WavCutterService;
import org.springframework.web.bind.annotation.CrossOrigin;

import java.nio.file.Files;
import java.nio.file.Path;
import java.io.IOException;

// Autorise le front à envoyer des requetes au back
@CrossOrigin(origins = "http://localhost:4200")
@RestController
public class WavCutterController {

	private final WavCutterService wavCutterService;

	public WavCutterController(WavCutterService wavCutterService) {
		this.wavCutterService = wavCutterService;
	}


	@GetMapping("/")
	public String home() {
		return "Backend WAV Cutter is running";
	}

	@PostMapping("/api/wav/cut")
	public ResponseEntity<byte[]> cutWav(
			@RequestParam("file") MultipartFile fileWav,
			@RequestParam("startSeconds") long startSeconds,
			@RequestParam("endSeconds") long endSeconds)
			throws IOException {
		Path outputWav = wavCutterService.cutWav(fileWav, startSeconds, endSeconds);

		// Copie le contenu du WAV découpé dans audioBytes.
		byte[] audioBytes = Files.readAllBytes(outputWav);

		wavCutterService.deleteTemporaryFiles(outputWav);

		// Renvoie le WAV découpé au client afin qu'il puisse le télécharger.
		return ResponseEntity.ok()
	        .header(
	                HttpHeaders.CONTENT_DISPOSITION,
	                "attachment; filename=\"output.wav\"")
	        .contentType(MediaType.parseMediaType("audio/wav"))
	        .body(audioBytes);
	}
}
