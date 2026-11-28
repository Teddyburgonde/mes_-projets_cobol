import { afterNextRender, Component, ElementRef, inject, signal, viewChild } from '@angular/core';
import { form, FormField } from '@angular/forms/signals';
import { WavCutter as WavCutterService } from '../../services/wav-cutter';
import WaveSurfer from 'wavesurfer.js';

@Component({
	selector: 'app-wav-cutter',
	imports: [FormField],
	templateUrl: './wav-cutter.html',
	styleUrl: './wav-cutter.scss',
})
export class WavCutter {
	private wavCutterService = inject(WavCutterService);
	waveform = viewChild.required<ElementRef<HTMLDivElement>>('waveform');
	private waveSurfer?: WaveSurfer;

	isCutting = signal(false);
	selectedFile = signal<File | null>(null);
	cutTimes = signal({
		startSeconds: 0,
		endSeconds: 0,
	});
	cutTimesForm = form(this.cutTimes);
	outputUrl = signal<string | null>(null);

	constructor() {
		afterNextRender(() => {
			// Crée le lecteur WaveSurfer et dessine les ondes.
			this.waveSurfer = WaveSurfer.create({
				container: this.waveform().nativeElement,
				waveColor: '#535353',
				progressColor: '#1db954',
				cursorColor: '#ffffff',
				height: 96,
			});
		});
	}

	onFileSelected(event: Event): void {
		const input = event.target as HTMLInputElement;
		this.selectedFile.set(input.files?.[0] ?? null);
	}

	cutAudio(): void {
		const file = this.selectedFile();
		if (file === null) {
			return;
		}
		const times = this.cutTimes();
		this.isCutting.set(true);
		this.wavCutterService
			.cutWav(file, times.startSeconds, times.endSeconds)
			.subscribe({
				next: (wavBlob) => {
					this.outputUrl.set(URL.createObjectURL(wavBlob));
					this.waveSurfer?.loadBlob(wavBlob);
					this.isCutting.set(false);
				},
				error: (error) => {
					console.error(error);
					this.isCutting.set(false);
				},
			});
	}

	togglePlayback(): void {
		this.waveSurfer?.playPause();
	}
}
