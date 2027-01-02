-- METRO PIEGHEVOLE (stella N, melee): le stoccate lunghe a scatti restano. Al primo colpo e poi ogni
-- quarto, accanto al nemico si pianta il metro da falegname e si apre a scatti verso l'alto, "CLIC! CLIC!",
-- con le tacche che contano i metri. "QUANTO SEI ALTO?": l'ultima stecca si piega a squadra sopra la sua
-- testa come la misura-altezza del dottore (cerchio d'avviso), poi il metro si richiude di colpo e "TOC!"
-- gliela schiaccia in testa: "UN METRO E VENTI!", e lui resta piu' basso per un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 205, 40)
	local BLK = Color3.fromRGB(35, 35, 40)
	local BRASS = Color3.fromRGB(200, 160, 70)

	-- stecca piatta da a a b (la faccia guarda verso "up")
	local function seg(p, a, b, up)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(0.55, 0.18, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, up)
	end

	local function measure(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.metroT = G.now() + 3.6
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLK
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 2.4
		local L, N, life = 1.6, 5, 3.4
		local segs, joints = {}, {}
		for i = 1, N + 1 do
			segs[i] = S.part({ size = Vector3.new(0.55, 0.18, L), color = (i % 2 == 1) and cY or cY:Lerp(cB, 0.15), life = life })
			joints[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BRASS, mat = "Metal", life = life })
		end
		local tip = S.part({ size = Vector3.new(0.62, 0.24, 0.3), color = cB, life = life })
		-- phi = quanto e' piegato a zig-zag (1.5 chiuso, 0 dritto); th = squadra dell'ultima stecca
		local st = { phi = 1.5, th = 0, base = G.pos(u) + UP * 2 }
		S.loop(function()
			if not segs[1].Parent then
				return false
			end
			local a = st.base
			for i = 1, N do
				local s = (i % 2 == 0) and 1 or -1
				local b = a + (UP * math.cos(st.phi) + side * (s * math.sin(st.phi))) * L
				seg(segs[i], a, b, d)
				joints[i].CFrame = CFrame.new(b)
				a = b
			end
			local dir6 = UP * math.cos(st.th) - side * math.sin(st.th)
			local b = a + dir6 * 2.6
			seg(segs[N + 1], a, b, d)
			joints[N + 1].CFrame = CFrame.new(st.base)
			tip.CFrame = CFrame.lookAt(b, b + dir6, d)
			return true
		end, life)
		S.say(u.model, "UN ATTIMO, MISURO!", cY, 0.7)
		local from = st.base
		S.anim(0.35, function(a)
			st.base = from:Lerp(B, a) + UP * 4 * math.sin(a * math.pi)
		end)
		S.seq({
			{ 0.4, function()
				local shown = 0
				S.anim(0.6, function(a)
					st.phi = 1.5 * (1 - a)
					local n = math.floor(a * 3.99)
					if n > shown then
						shown = n
						S.show("label", B + UP * (2 + n * 2.4), { tx = "CLIC! " .. n .. " m", c = cB, size = 0.6 })
					end
				end)
			end },
			{ 1.05, function()
				if not (u.alive and segs[1].Parent) then
					return
				end
				S.anim(0.25, function(a)
					st.th = 1.57 * S.ease.back(a)
				end)
				S.say(tip, "QUANTO SEI ALTO?", cY, 0.8)
				S.warn(P, 3, 0.75, c)
			end },
			{ 1.8, function()
				if not (u.alive and segs[1].Parent) then
					return
				end
				S.anim(0.12, function(a)
					st.phi = 1.12 * a
				end)
				S.show("label", P + UP * 7, { tx = "TOC!", c = cY, size = 1.2 })
				local n, list = S.hit(u, P, 3, 7 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 3, 0.6, u)
				end
				S.fx("thud", { pos = P, r = 3 })
			end },
			{ 2.15, function()
				S.show("label", P + UP * 5, { tx = "UN METRO E VENTI!", c = cB, size = 0.9 })
			end },
			{ 2.5, function()
				S.anim(0.35, function(a)
					st.th = 1.57 * (1 - a)
					st.phi = 1.12 + 0.38 * a
				end)
				S.say(B + UP * 4, "CLIC CLIC CLIC", cY, 0.5)
			end },
			{ 2.9, function()
				for i = 1, N + 1 do
					S.fade(segs[i], 0.3)
					S.fade(joints[i], 0.3)
				end
				S.fade(tip, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.metroT or 0) then
				return
			end
			measure(ps, item, w)
		end,
	}
end
