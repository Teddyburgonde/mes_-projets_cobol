import { TestBed } from '@angular/core/testing';

import { WavCutter } from './wav-cutter';

describe('WavCutter', () => {
  let service: WavCutter;

  beforeEach(() => {
    TestBed.configureTestingModule({});
    service = TestBed.inject(WavCutter);
  });

  it('should be created', () => {
    expect(service).toBeTruthy();
  });
});
