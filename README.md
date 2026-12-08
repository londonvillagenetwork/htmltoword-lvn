# Ruby Html to word Gem 

This simple gem allows you to create MS Word docx documents from simple html documents. This makes it easy to create dynamic reports and forms that can be downloaded by your users as simple MS Word docx files.

Add this line to your application's Gemfile:

    gem 'htmltoword'

And then execute:

    $ bundle

Or install it yourself as:

    $ gem install htmltoword


**Note:** Since version 0.4.0 the ```create``` method will return a string with the contents of the file. If you want to save the file please use ```create_and_save```. See the usage for more

### Security warnings
In versions `0.7.0` and `1.0.0` we introduced a security vulnerability when allowing
the use of local images since no check to the files was done, potentially exposing 
sensitive files in the output zipfile.

Version `1.1.0` doesn't allow the use of local images but uses an insecure `open`

## Usage

### Standalone

By default, the file will be saved at the specified location. In case you want to handle the contents of the file
as a string and do what suits you best, you can specify that when calling the create function.

Using the default word file as template
```ruby
require 'htmltoword'

my_html = '<html><head></head><body><p>Hello</p></body></html>'
document = Htmltoword::Document.create(my_html)
file = Htmltoword::Document.create_and_save(my_html, file_path)
```

Using your custom word file as a template, where you can setup your own style for normal text, h1,h2, etc.
```ruby
require 'htmltoword'

# Configure the location of your custom templates
Htmltoword.config.custom_templates_path = 'some_path'

my_html = '<html><head></head><body><p>Hello</p></body></html>'
document = Htmltoword::Document.create(my_html, word_template_file_name)
file = Htmltoword::Document.create_and_save(my_html, file_path, word_template_file_name)
```

The ```create``` function will return a string with the file, so you can do with it what you consider best.
The ```create_and_save``` function will create the file in the specified file_path.

### With Rails
**For htmltoword version >= 0.2**
An action controller renderer has been defined, so there's no need to declare the mime-type and you can just respond to .docx format. It will look then for views with the extension ```.docx.erb``` which will provide the HTML that will be rendered in the Word file.

```ruby
# On your controller.
respond_to :docx

# filename and word_template are optional. By default it will name the file as your action and use the default template provided by the gem. The use of the .docx in the filename and word_template is optional.
def my_action
  # ...
  respond_with(@object, filename: 'my_file.docx', word_template: 'my_template.docx')
  # Alternatively, if you don't want to create the .docx.erb template you could
  respond_with(@object, content: '<html><head></head><body><p>Hello</p></body></html>', filename: 'my_file.docx')
end

def my_action2
  # ...
  respond_to do |format|
    format.docx do
      render docx: 'my_view', filename: 'my_file.docx'
      # Alternatively, if you don't want to create the .docx.erb template you could
      render docx: 'my_file.docx', content: '<html><head></head><body><p>Hello</p></body></html>'
    end
  end
end
```

Example of my_view.docx.erb
```
<h1> My custom template </h1>
<%= render partial: 'my_partial', collection: @objects, as: :item %>
```
Example of _my_partial.docx.erb
```
<h3><%= item.title %></h3>
<p> My html for item <%= item.id %> goes here </p>
```

**For htmltoword version <= 0.1.8**
```ruby
# Add mime-type in /config/initializers/mime_types.rb:
Mime::Type.register "application/vnd.openxmlformats-officedocument.wordprocessingml.document", :docx

# Add docx responder in your controller
def show
  respond_to do |format|
    format.docx do
      file = Htmltoword::Document.create params[:docx_html_source], "file_name.docx"
      send_file file.path, :disposition => "attachment"
    end
  end
end
```

```javascript
  // OPTIONAL: Use a jquery click handler to store the markup in a hidden form field before the form is submitted.
  // Using this strategy makes it easy to allow users to dynamically edit the document that will be turned
  // into a docx file, for example by toggling sections of a document.
  $('#download-as-docx').on('click', function () {
    $('input[name="docx_html_source"]').val('<!DOCTYPE html>\n' + $('.delivery').html());
  });
```

### Configure templates and xslt paths

From version 2.0 you can configure the location of default and custom templates and xslt files. By default templates are defined under ```lib/htmltoword/templates``` and xslt under ```lib/htmltoword/xslt```

```ruby
Htmltoword.configure do |config|
  config.custom_templates_path = 'path_for_custom_templates'
  # If you modify this path, there should be a 'default.docx' file in there
  config.default_templates_path = 'path_for_default_template'
  # If you modify this path, there should be a 'html_to_wordml.xslt' file in there
  config.default_xslt_path = 'some_path'
  # The use of additional custom xslt will come soon
  config.custom_xslt_path = 'some_path'
end
```

## Features

All standard html elements are supported and will create the closest equivalent in wordml. For example spans will create inline elements and divs will create block like elements.

### Highlighting text

You can add highlighting to text by wrapping it in a span with class h and adding a data style with a color that wordml supports (http://www.schemacentral.com/sc/ooxml/t-w_ST_HighlightColor.html) ie:

```html
<span class="h" data-style="green">This text will have a green highlight</span>
```

### Font sizes

A css `font-size` in `pt` or `px` (96 per inch, as for images), or `data-size` in points, sets the size of the text in
an element and everything in it: `p`, `div`, `span`, `li`, `td`, `th`, headings and so on. `data-size` takes
precedence over the style. A size on an inner element overrides an outer one:

```html
<p style="font-size:10pt">Small text<br>after a break, <b>bold</b> or <a href="https://example.com">linked</a></p>
<div data-size="9">
  <p>9pt</p>
  <p>9pt and <span style="font-size:12px">9pt as well</span></p>
</div>
<ul style="font-size:14px"><li>10.5pt</li></ul>
```

Word sizes text in half-points, so a size is rounded to the nearest half-point (`13px`, 9.75pt, becomes 10pt). The
paragraph mark gets the size too, so the end of a paragraph doesn't keep the template's larger line height. Other
units, such as `em`, `%` or `small`, are ignored and the text keeps the template's size. The same applies in headers
and footers.

### Page breaks

To create page breaks simply add a div with class -page-break ie:

```html
<div class="-page-break"></div>
````

### Line breaks

A `<br>` in a paragraph, heading (`h1`–`h6`) or table header cell, including inside inline elements such as `span`,
`b` or `a`, is a line break within the same paragraph, as Shift+Enter makes in Word. The paragraph keeps its style, so
a heading stays one heading over two lines:

```html
<h3>Impact report<br>2026</h3>
<p>Line one<br>Line two</p>
```

A `<br>` directly in a `div`, `li` or `td` starts a new paragraph instead.

### Images
Support for images is very basic. Images can be accessed via URL (`http://` or `https://`) or given inline as PNG or
JPEG base64 data URIs. Local file paths are never read. If the image doesn't have correctly defined it's width and
height it won't be included in the document (nor downloaded).

URL images are downloaded and stored within the document, unless `data-external="true"` is set, in which case the
document links to the URL instead.

How text wraps around an image is set with `data-wrap`:

| `data-wrap`        | Word's wrap setting                                         |
|--------------------|-------------------------------------------------------------|
| `inline` (default) | In line with text                                           |
| `square`           | Square: text wraps around the image's bounding box          |
| `tight`            | Tight: text wraps closely around the image                  |
| `through`          | Through: like tight, text can fill open areas of the image  |
| `top-and-bottom`   | Top and bottom: text only above and below the image         |
| `behind`           | Behind text                                                 |
| `in-front`         | In front of text                                            |

Sizes may be given in `px` (96 per inch, as in browsers), `cm`, `mm`, `in`, `pt` or `em`.

A wrapped image sits at the top of its paragraph, placed in the column by `data-align` (`left` (default), `center`
or `right`). A css `float: left` or `float: right` without `data-wrap` wraps square on that side.

**Limitations:**
- only sizing, wrapping and horizontal alignment are customisable

Examples:
```html
<img src="http://placehold.it/250x100.png" style="width: 250px; height: 100px">
<img src="http://placehold.it/250x100.png" data-width="250px" data-height="100px">
<img src="http://placehold.it/250x100.png" data-height="150px" style="width:250px; height:100px">
<img src="http://placehold.it/250x100.png" data-external="true" style="width: 250px; height: 100px">
<img src="data:image/png;base64,iVBORw0KGgo..." style="width: 250px; height: 100px">
<img src="http://placehold.it/250x100.png" data-wrap="tight" data-align="right" style="width: 250px; height: 100px">
<img src="http://placehold.it/250x100.png" style="float: left; width: 250px; height: 100px">
```

### Tables

Besides the classes in [docs/styles.md](docs/styles.md) (`ms-fill-[color]`, `ms-border-...`, `table-bordered`), tables
take these attributes. Lengths may be given in `cm`, `mm`, `in`, `pt` or `px` (96 per inch).

| Attribute | On | Effect |
|---|---|---|
| `data-width` | `td`, `th` | Column width, as a length or a % of the table's width. Read from the first row; a cell spanning columns shares its width between them, and columns without a width share what is left. The table then gets a fixed layout. |
| `data-height` | `tr` | Exact row height. Word clips content taller than this; an empty cell's paragraph is made as small as it can be so it fits. |
| `data-position` | `table` | `page-top` or `page-bottom`: a floating table placed against the page's edges, ignoring the margins and the header and footer distances, as wide as the page (read from the template) and without cell margins. It doesn't move the paragraphs around it. |
| `rowspan` | `td`, `th` | Merges the cell down the rows it spans, as Word's Merge Cells does. Cells are placed in the rows below as browsers place them, `colspan` included, and the merged cell keeps its width, borders, fill and vertical alignment. A rowspan running past the end of the table, or of its `thead`, `tbody` or `tfoot`, is ignored. |
| `style="vertical-align: …"` or `valign` | `td`, `th`, `tr` | Vertical alignment in the cell: `top`, `middle` or `bottom`. On a `tr` it applies to the row's cells; a cell's own takes precedence, and the style over `valign`. |

A `%` width is a share of the page's width for a table placed against the page, of the text between the margins for
other tables (the `margins:` option included), and of the cell for a table in a table.

Rows without text are left out, unless they have a height, a cell with a fill or borders, an image, or a cell merged
with a row above or below.

For example, a category and its share merged down the rows of its members, centred vertically:

```html
<table>
  <tr style="vertical-align:middle">
    <td class="right" rowspan="2">Black, Black British, Caribbean or African</td>
    <td class="center" rowspan="2">36</td>
    <td class="left">African</td>
    <td class="right">23</td>
  </tr>
  <tr style="vertical-align:middle">
    <td class="left">Caribbean</td>
    <td class="right">14</td>
  </tr>
</table>
```

For example, a two-colour bar across the top of every page, above a centred logo:

```ruby
header = <<~HTML
  <table data-position="page-top">
    <tr data-height="0.22cm">
      <td class="ms-fill-F7CA0D" data-width="35.5%"></td>
      <td class="ms-fill-15B6AF"></td>
    </tr>
  </table>
  <p class="center"><img src="https://example.com/logo.png" style="width:7.95cm; height:0.92cm"></p>
HTML
Htmltoword::Document.create(my_html, header: header)
```

### Headers, footers and page numbers

`header:` and `footer:` take HTML, converted like the body, which is shown on every page. `page_numbers:` adds a page
number using one of the designs in Word's Page Number gallery:

```ruby
Htmltoword::Document.create(my_html,
                            header: '<p>Quarterly report</p>',
                            footer: '<p>Confidential</p>',
                            page_numbers: true)

Htmltoword::Document.create(my_html, page_numbers: { position: :top, format: 'Plain Number 2' })
```

| Option     | Values                                                                                | Default        |
|------------|---------------------------------------------------------------------------------------|----------------|
| `position` | `:bottom` (in the footer, after its content), `:top` (in the header, before its content) | `:bottom`      |
| `format`   | `'Accent Bar 1'` (`1 \| Page`, left, with a thin bar), `'Plain Number 1'`, `'Plain Number 2'`, `'Plain Number 3'` (the number on the left, center or right), `'Bold Numbers 1'`, `'Bold Numbers 2'`, `'Bold Numbers 3'` (`Page X of Y` on the left, center or right) | `'Accent Bar 1'` |

Formats may also be given as symbols, such as `:plain_number_2`. With Rails, pass the same options to `render docx:`
or `respond_with`.

The header and footer replace the template's default header and footer of the same kind; a template's first-page and
even-page headers and footers are kept. A watermark is added to the generated header.

A header or footer that ends with a table gets an empty paragraph after it, as Word requires.

**Limitations:**
- lists in a header or footer take their numbering from the body's lists

### Language

`language:` sets the language Word checks spelling and grammar with. It takes a language tag and is English (UK),
`'en-GB'`, by default:

```ruby
Htmltoword::Document.create(my_html)                      # en-GB
Htmltoword::Document.create(my_html, language: 'fr-FR')
Htmltoword::Document.create(my_html, language: :en_us)    # en-US
Htmltoword::Document.create(my_html, language: nil)       # the template's own language
```

It is set as the default for all text, on any of the template's styles that set their own language, as the language
of the theme fonts, and in the document's properties. Only the language of Latin text changes; the template's
languages for East Asian and right-to-left text are kept. With Rails, pass it to `render docx:` or `respond_with`.

## Contributing / Extending

Word docx files are essentially just a zipped collection of xml files and resources.
This gem contains a standard empty MS Word docx file and a stylesheet to transform arbitrary html into wordml.
The basic functioning of this gem can be summarised as:

1. Transform inputed html to wordml.
2. Unzip empty word docx file bundled with gem and replace its document.xml content with the new transformed result of step 1.
3. Zip up contents again into a resulting .docx file.

For more info about WordML: http://rep.oio.dk/microsoft.com/officeschemas/wordprocessingml_article.htm

Contributions would be very much appreciated.

1. Fork it
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create new Pull Request

## License

(The MIT License)

Copyright © 2013:

* Cristina Matonte

* Nicholas Frandsen
