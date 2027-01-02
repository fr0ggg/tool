-- MEZZOGIORNO (stella P, shoot): il colpo infuocato della rivoltella resta. Al primo colpo e poi ogni quattro
-- sopra il nemico si accende un OROLOGIO DIGITALE gigante, giallo sole: "11:58"... "11:59"... (il cerchio e'
-- l'avviso, i due puntini lampeggiano). "12:00! MEZZOGIORNO IN PUNTO!": le cifre si staccano dal display e
-- gli cascano addosso una alla volta, "1", "2", e poi i due zeri gli si infilano attorno come anelli roventi.
-- Alla fine resta solo la scritta: "A TAVOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 200, 40)
	local PANEL = Color3.fromRGB(35, 30, 30)
	-- segmenti: a in alto, b alto destra, c basso destra, d in basso, e basso sinistra, f alto sinistra, g in mezzo
	local SEG = {
		{ 0, 1.4, true }, { 0.75, 0.7, false }, { 0.75, -0.7, false }, { 0, -1.4, true },
		{ -0.75, -0.7, false }, { -0.75, 0.7, false }, { 0, 0, true },
	}
	local DIG = {
		["0"] = "abcdef", ["1"] = "bc", ["2"] = "abged", ["5"] = "afgcd", ["8"] = "abcdefg", ["9"] = "abcdfg",
	}
	local XS = { -3.7, -1.6, 1.6, 3.7 }

	local function noon(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.noonBusy = G.now() + 3.2
		local k = S.mul(item)
		local cS = item.colors[1] or SUN
		local c = G.fxColor(item.fx, cS)
		G.after(0.1, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 60)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local L = 3.1
			local Q = P + UP * 11
			local face = CFrame.lookAt(Q, Q - d)
			local panel = S.part({ size = Vector3.new(10.4, 4.4, 0.4), cf = face, color = PANEL, life = L })
			local dots = {}
			for i = 1, 2 do
				dots[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.2), cf = face * CFrame.new(0, (i == 1) and 0.6 or -0.6, -0.3), color = cS, neon = true, life = L })
			end
			-- ogni cifra: centro (dp), girata (rot) e i suoi 7 segmenti
			local digits = {}
			for j = 1, 4 do
				local segs = {}
				for s = 1, 7 do
					local sz = SEG[s][3] and Vector3.new(1.2, 0.3, 0.2) or Vector3.new(0.3, 1.2, 0.2)
					segs[s] = S.part({ size = sz, color = cS, neon = true, transp = 1, life = L })
				end
				digits[j] = { segs = segs, dp = face * CFrame.new(XS[j], 0, -0.3), rot = 0 }
			end
			local function show(txt)
				for j = 1, 4 do
					local on = DIG[string.sub(txt, j, j)] or ""
					for s = 1, 7 do
						local letter = string.sub("abcdefg", s, s)
						digits[j].segs[s].Transparency = string.find(on, letter, 1, true) and 0 or 1
					end
				end
			end
			S.loop(function(dt, t)
				if not panel.Parent then
					return false
				end
				for j = 1, 4 do
					local dg = digits[j]
					local cf = dg.dp * CFrame.Angles(dg.rot, 0, 0)
					for s = 1, 7 do
						dg.segs[s].CFrame = cf * CFrame.new(SEG[s][1], SEG[s][2], 0)
					end
				end
				local blink = (math.floor(t * 4) % 2 == 0) and 0 or 1
				dots[1].Transparency = blink
				dots[2].Transparency = blink
				return u.alive
			end, L)
			show("1158")
			S.show("label", Q + UP * 4, { tx = "11:58...", c = cS, size = 0.8 })
			local function fall(j, at, dmg, flat, opts)
				G.after(at, function()
					if not u.alive then
						return
					end
					local dg = digits[j]
					local from = dg.dp
					local to = CFrame.lookAt(P + UP * 1.6, P + UP * 1.6 - d)
					S.anim(0.25, function(a)
						dg.dp = from:Lerp(to, a * a)
						if flat then
							dg.rot = -math.pi / 2 * a
						end
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = (j == 1) and "1!" or ((j == 2) and "2!" or "0!"), c = cS, size = 0.9 + j * 0.1 })
						opts.bag = w
						opts.fx = item.fx
						S.hit(u, P, 3.6, dmg, opts)
						for s = 1, 7 do
							S.fade(dg.segs[s], 0.5)
						end
					end)
				end, "mezzogiorno cifra")
			end
			S.seq({
				{ 0.55, function()
					show("1159")
					S.show("label", Q + UP * 4, { tx = "11:59...", c = cS, size = 0.9 })
					S.warn(P, 3.6, 1.0, c)
				end },
				{ 1.1, function()
					show("1200")
					S.show("label", Q + UP * 4.5, { tx = "12:00! MEZZOGIORNO IN PUNTO!", c = c, size = 1.1 })
					S.flash(Q, cS, 8)
				end },
				{ 2.45, function()
					S.show("label", P + UP * 9, { tx = "A TAVOLA!", c = cS, size = 1.4 })
					S.fade(panel, 0.4)
					S.fade(dots[1], 0.4)
					S.fade(dots[2], 0.4)
				end },
			})
			fall(1, 1.3, 3 * k, false, { knock = 0 })
			fall(2, 1.55, 3 * k, false, { knock = 0 })
			fall(3, 1.8, 4 * k, true, { knock = 0 })
			fall(4, 2.05, 6 * k, true, { knock = 12, up = 8 })
		end, "mezzogiorno")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.noonBusy or 0) then
				return
			end
			noon(ps, item, w)
		end,
	}
end
