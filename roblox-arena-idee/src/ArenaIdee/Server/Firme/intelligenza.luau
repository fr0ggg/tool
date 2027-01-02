-- INTELLIGENZA (stella T, shoot): le onde di cervello che inseguono il nemico e gli mandano in tilt la testa
-- restano. Al primo tiro e poi ogni quattro, fra te e lui spunta un MURO di mattoni rosa: il problema da
-- risolvere! Un'onda dritta ci sbatte contro: "BONK! PENSIERO DIRETTO... NO.". Allora ci pensi su: "PENSIERO
-- LATERALE!", per terra si disegna una curva a puntini che gira attorno al muro (con il cerchio e' l'avviso)
-- e un'onda fucsia la segue e lo prende di fianco. Infine nel muro si apre una porticina che nessuno aveva
-- visto: "...O BASTAVA LA PORTA!", e ne esce una ventata di punti di domanda che lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local FUCHSIA = Color3.fromRGB(230, 40, 160)
	local WOOD = Color3.fromRGB(150, 100, 60)

	local function bez(a, b, c, t)
		return a:Lerp(b, t):Lerp(b:Lerp(c, t), t)
	end

	local function go(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local cF = item.colors[2] or FUCHSIA
		local c = G.fxColor(item.fx, cF)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local W = P - d * 5
		local A = W - d * 3 + UP * 2.5
		local CTRL = W + sd * 10 + d * 2 + UP * 2.5
		local END = P + UP * 2.5
		local L = 3.6
		local WF = S.face(W, d)
		local wall = S.part({ size = Vector3.new(8, 6, 1), color = cP, mat = "Brick", life = L })
		local door = S.part({ size = Vector3.new(2, 3.6, 0.3), color = WOOD, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.fromRGB(250, 210, 60), life = L })
		local orb = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cF, neon = true, transp = 1, life = L })
		local dots = {}
		for i = 1, 6 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cF, neon = true, transp = 1, life = L })
		end
		-- y: muro che sale; door: anta (0 chiusa, 1 aperta); orbP: dove sta l'onda
		local st = { y = -6.5, door = 0, orbP = nil }
		S.loop(function(dt, t)
			if not wall.Parent then
				return false
			end
			local B = WF * CFrame.new(0, 3 + st.y, 0)
			wall.CFrame = B
			-- la porticina gira sul cardine di sinistra, verso il nemico
			local hinge = B * CFrame.new(-1, -1.2, 0.55) * CFrame.Angles(0, -st.door * 1.6, 0)
			door.CFrame = hinge * CFrame.new(1, 0, 0)
			knob.CFrame = hinge * CFrame.new(1.7, 0, 0.25)
			if st.orbP then
				orb.CFrame = CFrame.new(st.orbP)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -6.5 * (1 - S.ease.out(a))
		end)
		S.seq({
			{ 0.3, function()
				orb.Transparency = 0.1
				local from = G.pos(u) + UP * 0.5
				S.anim(0.25, function(a)
					st.orbP = from:Lerp(W - d * 0.8 + UP * 2.5, a)
				end)
			end },
			{ 0.55, function()
				orb.Transparency = 1
				S.show("label", W - d + UP * 6, { tx = "BONK!", c = cP, size = 1 })
				S.say(wall, "PENSIERO DIRETTO... NO.", cP, 0.6)
			end },
			{ 0.85, function()
				S.say(u.model, "PENSIERO LATERALE!", cF, 0.8)
				for i = 1, 6 do
					local p = bez(A, CTRL, END, i / 7)
					dots[i].CFrame = CFrame.new(S.ground(p) + UP * 0.3)
					dots[i].Transparency = 0.1
				end
				if e.alive and (G.pos(e) - P).Magnitude < 6 then
					END = G.pos(e)
				end
				S.warn(P, 3.5, 0.85, c)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				orb.Transparency = 0.1
				local seen = {}
				local prev = A
				S.anim(0.45, function(a)
					local p = bez(A, CTRL, END, a)
					st.orbP = p
					if a > 0.5 then
						S.sweep(u, prev, p, 2.4, 6 * k, { knock = 20, up = 6, fx = item.fx, bag = w }, seen)
					end
					prev = p
				end, function()
					S.show("label", END + UP * 4, { tx = "DI LATO!", c = cF, size = 1.1 })
					orb.Transparency = 1
					for i = 1, 6 do
						S.fade(dots[i], 0.3)
					end
				end)
			end },
			{ 2.0, function()
				S.anim(0.3, function(a)
					st.door = S.ease.back(a)
				end)
				S.say(door, "...O BASTAVA LA PORTA!", cF, 0.9)
				S.warn(W + d * 6, 4, 0.75, c)
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				S.show("glyphs", W + d * 4 + UP * 3, { tx = "???", c = cF, n = 8, mode = "burst" })
				S.fx("cone", { c = cP, dir = d, from = W + UP * 2, range = 12 })
				S.line(u, W, W + d * 11, 3, 6 * k, { knock = 16, stun = 0.8, fx = item.fx, bag = w })
			end },
			{ 3.15, function()
				for _, p in ipairs({ wall, door, knob, orb }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.intT or -10) < 3.8 then
				return
			end
			w.intT = G.now()
			go(ps, item, w)
		end,
	}
end
