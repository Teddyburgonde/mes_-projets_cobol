import { ComponentFixture, TestBed } from '@angular/core/testing';

import { WavCutter } from './wav-cutter';

describe('WavCutter', () => {
  let component: WavCutter;
  let fixture: ComponentFixture<WavCutter>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [WavCutter]
    })
    .compileComponents();

    fixture = TestBed.createComponent(WavCutter);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
