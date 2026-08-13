#!/usr/bin/env bash
set -e

cobc -x cub3d.cob

if [ -r /dev/tty ]; then
  ./cub3d </dev/tty | ffplay -autoexit -f image2pipe -framerate 60 -probesize 32 -vf "scale=800:600:flags=bilinear" -i -
else
  ./cub3d | ffplay -autoexit -f image2pipe -framerate 60 -probesize 32 -vf "scale=800:600:flags=bilinear" -i -
fi
