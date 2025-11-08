(define (export-vera filename
					 outfile
					 export-type
					 file-header
					 tile-bpp
					 tile-width
					 tile-height
					 tiled-file
					 bmp-file
					 pal-file)
  (let* ((image (car (gimp-file-load RUN-NONINTERACTIVE filename filename)))
		 (drawable (car (gimp-image-get-layers image))))
	(file-vera-export #:run-mode RUN-NONINTERACTIVE
					  #:image image
					  #:file outfile
					  #:options 0
					  #:export-type export-type
					  #:tile-bpp tile-bpp
					  #:tile-width tile-width
					  #:tile-height tile-height
					  #:header file-header
					  #:pal-file pal-file
					  #:tiled-file tiled-file
					  #:bmp-file bmp-file)
	(gimp-image-delete image)))
