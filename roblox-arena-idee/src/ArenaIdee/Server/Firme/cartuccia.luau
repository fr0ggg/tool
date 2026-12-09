-- CARTUCCIA (stella K, lancio): le cartucce lanciate che stordiscono restano. Al primo lancio e poi ogni
-- quarto una CARTUCCIA GIGANTE si pianta per terra dietro al nemico come in una console: "CLACK!". Ma
-- "NON PARTE..." (lo schermo sfarfalla). Tu ci soffi dentro, "FFFUUU!", e vola via un nuvolone di polvere.
-- "FUNZIONA!": dalla cartuccia partono due ONDE QUADRATE di pixel a 8 bit (il cerchio e' l'avviso),
-- "BIP!" e "BIIIP!", che spingono via e stordiscono chi trovano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 158)
	local LABEL = Color3.fromRGB(220, 50, 60)
	local GOLD = Color3.fromRGB(230, 190, 70)
	local DUST = Color3.fromRGB(190, 175, 150)
	local PIX = { Color3.fromRGB(255, 60, 200), Color3.fromRGB(60, 230, 255) }

	local function boot(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or GREY
		local cL = item.colors[2] or LABEL
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local C = P + d * 3
		local body = S.part({ size = Vector3.new(3.4, 3.8, 0.7), color = cB, life = 3.6 })
		local sticker = S.part({ size = Vector3.new(2.6, 2, 0.1), color = cL, life = 3.6 })
		local pins = S.part({ size = Vector3.new(2.8, 0.5, 0.75), color = GOLD, mat = "Metal", life = 3.6 })
		local st = { pos = G.pos(u) + UP * 3, tilt = 0, sink = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = S.face(st.pos + UP * (2.2 - st.sink), -d) * CFrame.Angles(st.tilt, 0, 0)
			body.CFrame = cf
			sticker.CFrame = cf * CFrame.new(0, 0.3, -0.4)
			pins.CFrame = cf * CFrame.new(0, -2.05, 0)
			return true
		end, 3.6)
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(C, a) + UP * (6 * math.sin(math.pi * a))
			st.tilt = (1 - a) * 9
		end, function()
			st.tilt = 0
			st.sink = 0.6
			S.show("label", C + UP * 6, { tx = "CLACK!", c = cL, size = 0.8 })
			S.fx("thud", { pos = C, r = 2 })
		end)
		S.seq({
			{ 0.55, function()
				S.say(body, "NON PARTE...", cB, 0.6)
				S.show("glitch", C + UP * 2, { c = PIX[1], c2 = PIX[2], r = 3 })
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.say(u.model, "FFFUUU!", DUST, 0.6)
				S.fx("cone", { c = DUST, dir = d, from = G.pos(u), range = 10 })
				S.show("smoke", C + UP * 2, { c = DUST, n = 8, r = 3 })
				S.anim(0.3, function(a)
					st.tilt = 0.25 * math.sin(a * math.pi * 3)
				end)
			end },
			{ 1.2, function()
				S.say(body, "FUNZIONA!", PIX[2], 0.8)
				S.show("glyphs", C + UP * 3, { tx = "♪", c = PIX[1], n = 6 })
				S.warn(C, 7, 0.7, PIX[1])
			end },
		})
		-- le onde quadrate: quattro barre di pixel che si allargano attorno alla cartuccia
		local bars = {}
		for i = 1, 4 do
			bars[i] = S.part({ size = Vector3.new(1, 1.2, 0.6), color = PIX[1], neon = true, transp = 1, life = 3.2 })
		end
		local function wave(n, dmg, opts, tx)
			local col = PIX[n]
			local seen = {}
			S.show("label", C + UP * 6, { tx = tx, c = col, size = 1 })
			S.anim(0.5, function(a)
				local h = 0.8 + 7.5 * a
				for i = 1, 4 do
					local b = bars[i]
					if b.Parent then
						local ang = i * math.pi / 2
						local nrm = Vector3.new(math.cos(ang), 0, math.sin(ang))
						b.Color = col
						b.Transparency = 0.1 + 0.6 * a
						b.Size = Vector3.new(h * 2, 1.2, 0.6)
						b.CFrame = CFrame.lookAt(C + nrm * h + UP * 1.2, C + nrm * (h + 1) + UP * 1.2)
					end
				end
				if not u.alive then
					return
				end
				local list = S.targets(u.team, C, h + 1.5)
				for j = 1, #list do
					local t = list[j].u
					local tp = G.pos(t)
					local cheb = math.max(math.abs(tp.X - C.X), math.abs(tp.Z - C.Z))
					if not seen[t] and math.abs(cheb - h) < 1.6 then
						seen[t] = true
						S.hitOne(u, t, dmg, opts)
						S.show("glitch", tp, { c = col, c2 = PIX[3 - n], r = 2 })
					end
				end
			end, function()
				for i = 1, 4 do
					bars[i].Transparency = 1
				end
			end)
		end
		S.seq({
			{ 1.9, function()
				wave(1, 6 * k, { knock = 22, fx = item.fx, bag = w }, "BIP!")
				S.warn(C, 7, 0.55, PIX[2])
			end },
			{ 2.45, function()
				wave(2, 6 * k, { knock = 28, up = 10, stun = 0.6, fx = item.fx, bag = w }, "BIIIP!")
			end },
			{ 3.05, function()
				S.anim(0.25, function(a)
					st.sink = 0.6 - 1.5 * a
				end)
				S.fade(body, 0.4)
				S.fade(sticker, 0.4)
				S.fade(pins, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cartBusy or 0) then
				return
			end
			w.cartBusy = G.now() + 3.2
			boot(ps, item, w)
		end,
	}
end
