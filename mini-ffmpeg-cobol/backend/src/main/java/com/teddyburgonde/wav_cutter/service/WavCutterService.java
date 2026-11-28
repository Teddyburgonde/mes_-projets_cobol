package com.teddyburgonde.wav_cutter.service;

import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.nio.file.Path;
import java.nio.file.Files;
import java.io.IOException;
import java.io.BufferedWriter;
import java.io.OutputStreamWriter;

@Service
public class WavCutterService {

	// Découpe le WAV entre deux temps et renvoie l'adresse du WAV créé.
	public Path cutWav(MultipartFile fileWav, long startSeconds, long endSeconds) throws IOException {

		Path tempDirectory = Files.createTempDirectory("wav-cutter-");
		Path inputWav = tempDirectory.resolve("input.wav");

		// Copie le contenu du fichier fileWav dans inputWav
		fileWav.transferTo(inputWav);

		// Prépare l'adresse du fichier WAV qui sera créé après la découpe.
		tempDirectory.resolve("output.wav");

		try {
			// Prépare l'adresse de l'exécutable COBOL à lancer.
			Path cobolProgram = Path.of("..", "cobol", "wav-cutter")
					.toAbsolutePath();
			// Prépare la commande qui lancera l'exécutable COBOL.
			ProcessBuilder processBuilder = new ProcessBuilder(
					cobolProgram.toString());
			// Lance l'exécutable COBOL et le stocke dans process.
			Process process = processBuilder.start();

			// Crée le canal où Java écrit les réponses attendues par wav-cutter.
			BufferedWriter writer = new BufferedWriter(
					new OutputStreamWriter(process.getOutputStream()));
			// Prépare l'adresse du fichier WAV découpé.
			Path outputWav = tempDirectory.resolve("output.wav");

			// Écrit le chemin du fichier WAV source dans l'entrée de wav-cutter (exécutable).
			writer.write(inputWav.toString());
			writer.newLine();
			// Écrit le temps de début dans l'entrée de wav-cutter.
			writer.write(Long.toString(startSeconds));
			writer.newLine();
			// Écrit le temps de fin dans l'entrée de wav-cutter.
			writer.write(Long.toString(endSeconds));
			writer.newLine();
			// Écrit le chemin du WAV découpé dans l'entrée de wav-cutter.
			writer.write(outputWav.toString());
			writer.newLine();
			// Transmet toutes les valeurs écrites au programme wav-cutter.
			writer.flush();

			int exitCode = process.waitFor();
			if (exitCode != 0)
				throw new RuntimeException("Erreur lors de la découpe audio, code : " + exitCode);
			if (!Files.exists(outputWav))
				throw new RuntimeException(
						"Erreur : le fichier WAV découpé n'a pas été créé.");
			return outputWav;
		} catch (InterruptedException e) {
			Thread.currentThread().interrupt();
			throw new IOException("La découpe du fichier WAV a été interrompue.", e);
		}
	}

	// Supprime les deux fichiers temporaires, puis leur dossier.
	public void deleteTemporaryFiles(Path outputWav) throws IOException {
		Path tempDirectory = outputWav.getParent();
		Path inputWav = tempDirectory.resolve("input.wav");

		Files.deleteIfExists(inputWav);
		Files.deleteIfExists(outputWav);
		Files.deleteIfExists(tempDirectory);
	}
}
