# frozen_string_literal: true

require 'stringio'

module Htmltoword
  module Helpers
    # Reads the size in pixels of PNG, JPEG and GIF images from their headers
    module ImageSizeHelper
      PNG_SIGNATURE = "\x89PNG\r\n\x1A\n".b.freeze
      JPEG_SIGNATURE = "\xFF\xD8".b.freeze
      GIF_SIGNATURES = ['GIF87a'.b, 'GIF89a'.b].freeze

      private

        # [width, height] in pixels, or nil when the format is not known or the header can't be read
        def image_pixel_size(data)
          return nil unless data

          data = data.b
          size = if data.start_with?(PNG_SIGNATURE)
                   parse_png_dimensions(data)
                 elsif data.start_with?(JPEG_SIGNATURE)
                   parse_jpeg_dimensions(data)
                 elsif GIF_SIGNATURES.any? { |signature| data.start_with?(signature) }
                   parse_gif_dimensions(data)
                 end
          size if size&.all?(&:positive?)
        end

        def parse_png_dimensions(data)
          return nil unless data && data.bytesize >= 24

          return nil unless data.start_with?(PNG_SIGNATURE)

          header = data[8, 16]
          chunk_length = header[0, 4].unpack1('N')
          chunk_type = header[4, 4]
          return nil unless chunk_type == 'IHDR' && chunk_length == 13

          width, height = header[8, 8].unpack('N2')
          [width, height]
        rescue StandardError
          nil
        end

        def parse_jpeg_dimensions(data)
          return nil unless data && data.bytesize > 4

          io = StringIO.new(data)
          return nil unless io.read(2) == JPEG_SIGNATURE

          loop do
            marker = io.read(2)
            return nil unless marker && marker.bytesize == 2

            while marker.getbyte(0) != 0xFF
              marker = marker[1] + io.read(1)
              return nil unless marker
            end

            marker_byte = marker.getbyte(1)

            if marker_byte >= 0xC0 && marker_byte <= 0xC3
              length = io.read(2).unpack1('n')
              precision = io.read(1)
              height = io.read(2).unpack1('n')
              width = io.read(2).unpack1('n')
              return [width, height]
            elsif marker_byte == 0xD9 || marker_byte == 0xDA
              break
            else
              length = io.read(2).unpack1('n')
              io.seek(length - 2, IO::SEEK_CUR)
            end
          end

          nil
        rescue StandardError
          nil
        end

        def parse_gif_dimensions(data)
          return nil unless data && data.bytesize >= 10

          data[6, 4].unpack('v2')
        rescue StandardError
          nil
        end
    end
  end
end
