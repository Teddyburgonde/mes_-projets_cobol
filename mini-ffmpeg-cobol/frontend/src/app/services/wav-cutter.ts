import { Injectable, inject} from '@angular/core';
import { Observable } from 'rxjs';
import { HttpClient } from '@angular/common/http';

@Injectable({
  providedIn: 'root',
})
export class WavCutter {
	private http = inject(HttpClient);
	private apiUrl =  'http://localhost:8080/api/wav/cut';
	// Observable<Blob> c'est le fichier wav
	cutWav(file: File, startSeconds: number, endSeconds: number): Observable<Blob> {
		const formData = new FormData();
		formData.append('file', file);
		formData.append('startSeconds', startSeconds.toString());
		formData.append('endSeconds', endSeconds.toString());

		// { responseType: 'blob' } Indique que le backend renvoie un fichier WAV.
		return this.http.post(this.apiUrl, formData, { responseType: 'blob' });
	}
}
