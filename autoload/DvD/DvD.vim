vim9script

const dvd = [
'⠀⠀⣸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠀⠀⢀⣾⣿⣿⣿⣿⣿⣿⣿⣿⣶⣦⡀',
'⠀⢠⣿⣿⡿⠀⠀⠈⢹⣿⣿⡿⣿⣿⣇⠀⣠⣿⣿⠟⣽⣿⣿⠇⠀⠀⢹⣿⣿⣿',
'⠀⢸⣿⣿⡇⠀⢀⣠⣾⣿⡿⠃⢹⣿⣿⣶⣿⡿⠋⢰⣿⣿⡿⠀⠀⣠⣼⣿⣿⠏',
'⠀⣿⣿⣿⣿⣿⣿⠿⠟⠋⠁⠀⠀⢿⣿⣿⠏⠀⠀⢸⣿⣿⣿⣿⣿⡿⠟⠋⠁ ',
'⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣀⣀⣸⣟⣁⣀⣀⡀           ',
'⣠⣴⣶⣾⣿⣿⣻⡟⣻⣿⢻⣿⡟⣛⢻⣿⡟⣛⣿⡿⣛⣛⢻⣿⣿⣶⣦⣄⡀ ',
'⠉⠛⠻⠿⠿⠿⠷⣼⣿⣿⣼⣿⣧⣭⣼⣿⣧⣭⣿⣿⣬⡭⠾⠿⠿⠿⠛⠉⠀ ',
]

const patate = [
'          ▓▓▓▓▓▓▓▓▓ ',
'      █▓▓▓▓▓▓▓▓▓▒▒▓▓',
'   █▓▓▓▓▓▓▓▓▓▓▓▓▓▒▒▒',
' █▓▓▓▓▓▓▓▓▓▒▒▒▓▒▒▒▒▓',
'▓▓▓▓▓▓▓▓▓▓▓▓▒▒▒▒▒▓  ',
'▓▓▓▓▓▓▓▒▒▒▒▒▒▓▒▒▒   ',
'▓▓▓▒▒▒▒▒▒▒▒▒▒▒▒     ',
'  ▓▓▒▒▒▒▒▒▒▒        '
]

def IsBlank(ch: string): bool
	return ch == ' ' || ch == "\u2800"
enddef

def HsvToHex(h: float, s: float, v: float): string
	var c = v * s
	var x = c * (1.0 - abs(fmod(h / 60.0, 2.0) - 1.0))
	var m = v - c
	var r = 0.0
	var g = 0.0
	var b = 0.0
	if h < 60
		r = c | g = x | b = 0.0
	elseif h < 120
		r = x | g = c | b = 0.0
	elseif h < 180
		r = 0.0 | g = c | b = x
	elseif h < 240
		r = 0.0 | g = x | b = c
	elseif h < 300
		r = x | g = 0.0 | b = c
	else
		r = c | g = 0.0 | b = x
	endif
	var ri = float2nr((r + m) * 255.0)
	var gi = float2nr((g + m) * 255.0)
	var bi = float2nr((b + m) * 255.0)
	return printf('#%02x%02x%02x', ri, gi, bi)
enddef

def BuildMask(lines: list<string>): list<list<number>>
	var mask: list<list<number>> = []
	for idx in range(len(lines))
		var chars = split(lines[idx], '\zs')
		var col = 1
		var start = 0
		for ch in chars
			if IsBlank(ch)
				if start == 0
					start = col
				endif
			else
				if start != 0
					add(mask, [start, col - 1, idx + 1, idx + 1])
					start = 0
				endif
			endif
			col += 1
		endfor
		if start != 0
			add(mask, [start, col - 1, idx + 1, idx + 1])
		endif
	endfor
	return mask
enddef

var lst_instance: list<number> = []

abstract class DvDBase
	var popup: number
	var dx: number = 1
	var dy: number = 1
	var timer: number
	var hue: float = 0.0
	var id: number = 0
	static var unique_id: number = 0
	var hi: string

	def Init(lines: list<string>)
		this.hue = (rand() % 360) * 1.0
		this.id = unique_id
		unique_id += 1
		this.hi = 'inline_color_' .. this.id
		


		const x = rand() % (&columns - strcharlen(lines[0]) + 1) + 1
		const y = rand() % (&lines - len(lines) + 1) + 1

		this.popup = popup_create(lines, {
			line: y,
			col: x,
			minwidth: strcharlen(lines[0]), 
			minheight: len(lines),
			border: [0, 0, 0, 0],
			padding: [0, 0, 0, 0],
			mask: BuildMask(lines),
			callback: (_, _) => {
				timer_stop(this.timer)
			}
		})
		lst_instance += [this.popup]
		this.ChangeColor()
		# Randomize the initial direction
		this.dx = (rand() % 2) * 2 - 1
		this.dy = (rand() % 2) * 2 - 1
		this.timer = timer_start(50, this.Loop, {repeat: -1})
	enddef

	abstract def ChangeColor()

	def Loop(timer: number)
		if this.popup == 0
			return
		endif
		var pos = popup_getpos(this.popup)
		if pos == {}
			return
		endif
		var w = pos.width
		var h = pos.height
		var line = pos.line
		var col = pos.col

		var max_col = &columns - w + 1
		var max_line = &lines - h + 1

		var dx = this.dx
		var dy = this.dy

		if col + dx < 1
			dx = 1
			this.ChangeColor()
		elseif col + dx > max_col
			dx = -1
			this.ChangeColor()
		endif
		if line + dy < 1
			dy = 1
			this.ChangeColor()
		elseif line + dy > max_line
			dy = -1
			this.ChangeColor()
		endif

		this.dx = dx
		this.dy = dy

		call popup_move(this.popup, {line: line + dy, col: col + dx})
	enddef
endclass

export class DvD extends DvDBase
	def new()

		super.Init(dvd)
	enddef

	def ChangeColor()
		this.hue = fmod(this.hue + 47.0, 360.0)
		var col = HsvToHex(this.hue, 0.85, 1.0)
		execute 'hi ' .. this.hi .. ' guifg=' .. col .. ' guibg=NONE'
		popup_setoptions(this.popup, {highlight: this.hi})
	enddef
endclass

export class Patate extends DvDBase
	def new()
		super.Init(patate)
		hi PatateColor guifg=#9c4615 guibg=NONE
		popup_setoptions(this.popup, {highlight: 'PatateColor'})
	enddef

	def ChangeColor()
	enddef
endclass

export def CreatePatate(nb: number)
	try 
		g:SupraNotification(['Supra-Potatoe', 'use **:DvDStop** to clear the screen'], {icon: '🥔'})
	catch
		echom 'Supra-Potatoe: use **:DvDStop** to clear the screen'
	endtry
	timer_start(10, (_) => Patate.new(), {repeat: nb})
enddef

export def CreateDvD(nb: number)
	try 
		g:SupraNotification(['Supra-Potatoe', 'use **:DvDStop** to clear the screen'], {icon: '🥔'})
	catch
		echom 'Supra-Potatoe: use **:DvDStop** to clear the screen'
	endtry
	timer_start(10, (_) => DvD.new(), {repeat: nb})
enddef


export def Stop()
	for id in lst_instance
		popup_close(id)
	endfor
	lst_instance = []
enddef
