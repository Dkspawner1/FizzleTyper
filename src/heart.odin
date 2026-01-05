package main

import "vendor:raylib"

MAX_HEARTS :: 5

Heart :: struct{
    texture : raylib.Texture,
    rectangle: raylib.Rectangle
}