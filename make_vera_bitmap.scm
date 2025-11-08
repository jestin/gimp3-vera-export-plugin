(define (make-vera-bitmap filename
						  outfile
						  file-header
						  orig-width
						  orig-height
						  bpp
						  bmp-file
						  pal-file)
  (let* (
		 (image (car (gimp-file-load RUN-NONINTERACTIVE filename filename)))
		 (drawable (car (gimp-image-get-layers image)))
		 (cropped-width (/ (* 320 orig-height) 240))
		 (x-off (/ (- orig-width cropped-width) 2))
		 )
	(gimp-image-crop image cropped-width orig-height x-off 0)
	(gimp-image-scale image 320 240)
	(gimp-image-convert-indexed image CONVERT-DITHER-FIXED CONVERT-PALETTE-GENERATE
								(expt 2 (if (string=? bpp "1bpp") 1
													  (if (string=? bpp "2bpp") 2
														(if (string=? bpp "4bpp") 4
														  (if (string=? bpp "8bpp") 8
															4)))))
								0 0 "")
	(file-vera-export #:run-mode RUN-NONINTERACTIVE
					  #:image image
					  #:file outfile
					  #:options 0
					  #:export-type "bitmap"
					  #:tile-bpp bpp
					  #:header file-header
					  #:pal-file pal-file
					  #:tiled-file 0
					  #:bmp-file bmp-file)
	(gimp-image-delete image)
	)
  )
