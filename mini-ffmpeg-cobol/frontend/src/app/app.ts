import { Component, signal } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { WavCutter } from './components/wav-cutter/wav-cutter';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, WavCutter],
  templateUrl: './app.html',
  styleUrl: './app.scss'
})
export class App {
  protected readonly title = signal('wav-cutter-front');
}
