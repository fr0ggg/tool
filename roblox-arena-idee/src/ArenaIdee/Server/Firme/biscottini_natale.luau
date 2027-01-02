-- BISCOTTINI DI NATALE (stella T, shoot): i biscotti piatti che volano lontano e tornano indietro restano. Al
-- primo tiro e poi ogni cinque, accanto al nemico atterra la grande SCATOLA DI LATTA rossa dei biscotti, con i
-- fiocchi di neve sul coperchio: "BISCOTTI!". Il coperchio salta... ma dentro c'e' il cucito della nonna:
-- "...FILO E BOTTONI?!". Il rocchetto gli corre attorno e lo avvolge di filo, i bottoni gli saltano addosso,
-- "TIC! TIC! TIC!" (il cerchio e' l'avviso), e alla fine dal fondo escono davvero i biscotti a stella, che gli
-- girano attorno e lo sbalzano via: "ECCOLI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(225, 170, 100)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local RED = Color3.fromRGB(200, 30, 40)
	local THREAD = Color3.fromRGB(80, 140, 230)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.Size = Vector3.new(w, w, 0.05)
			p.CFrame = CFrame.new(a)
			return
		end
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, UP)
	end

	local function tin(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DOUGH
		local cW = item.colors[2] or WHITE
		local cR = item.colors[3] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = P + side * 3.6
		local L = 3.6
		local box = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 4, 4), color = cR, mat = "Metal", life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.15, 4.15), color = cW, mat = "Metal", life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 4.2, 4.2), color = cR, mat = "Metal", life = L })
		local flake = S.part({ size = Vector3.new(1.4, 0.1, 0.25), color = cW, neon = true, life = L })
		local spool = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1, 1), color = THREAD, mat = "Fabric", transp = 1, life = L })
		local threads = {}
		for i = 1, 12 do
			threads[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = THREAD, mat = "Fabric", transp = 1, life = L })
		end
		local cookies = {}
		for i = 1, 5 do
			cookies[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.5, 1.5), color = cD, transp = 1, life = L })
		end
		-- drop = caduta della scatola, lid = coperchio (0 chiuso .. 1 aperto), wrap = fili avvolti (0..12),
		-- sp = rocchetto in giro, ck = biscotti fuori (0..1), ckr = raggio del giro dei biscotti
		local st = { drop = 10, lid = 0, wrap = 0, sp = 0, ck = 0, ckr = 0.5, on = true }
		S.loop(function(dt, t)
			if not (st.on and box.Parent) then
				return false
			end
			local O = T + UP * st.drop
			box.CFrame = CFrame.new(O + UP * 0.8) * ROT
			band.CFrame = CFrame.new(O + UP * 0.8) * ROT
			local hinge = O + UP * 1.7 - side * 2.1
			local lc = CFrame.new(hinge) * CFrame.fromAxisAngle(d, st.lid * 1.9) * CFrame.new(side * 2.1)
			lid.CFrame = lc * ROT
			flake.CFrame = lc * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, t * 0.5, 0)
			if st.sp > 0 then
				local an = t * 9
				spool.Transparency = 0
				spool.CFrame = CFrame.new(P + Vector3.new(math.cos(an), 0, math.sin(an)) * 2.2 + UP * (0.8 + 0.4 * math.sin(t * 5))) * ROT
			end
			for i = 1, 12 do
				local lv = (i <= 6) and 0 or 1
				local j = (i - 1) % 6
				local a1 = j * math.pi / 3
				local a2 = (j + 1) * math.pi / 3
				local h = UP * (1 + lv * 1.3)
				rod(threads[i], P + h + Vector3.new(math.cos(a1), 0, math.sin(a1)) * 1.9, P + h + Vector3.new(math.cos(a2), 0, math.sin(a2)) * 1.9, 0.15)
				threads[i].Transparency = (st.wrap >= i) and 0 or 1
			end
			for i = 1, 5 do
				local an = t * 6 + i * math.pi * 2 / 5
				local from = O + UP * 1.5
				local ring = P + Vector3.new(math.cos(an), 0, math.sin(an)) * st.ckr + UP * 2.2
				cookies[i].CFrame = CFrame.new(from:Lerp(ring, st.ck)) * CFrame.Angles(0, an, math.pi / 2 + 0.3)
			end
			return true
		end, L)
		S.say(T + UP * 6, "BISCOTTI!", cR, 0.7)
		S.anim(0.4, function(a)
			st.drop = 10 * (1 - a) * (1 - a)
		end, function()
			S.fx("thud", { pos = T, r = 2.5 })
		end)
		S.seq({
			{ 0.5, function()
				S.anim(0.25, function(a)
					st.lid = S.ease.back(a)
				end)
				S.say(T + UP * 5, "...FILO E BOTTONI?!", cW, 0.9)
				S.warn(P, 3.5, 0.95, c)
			end },
			{ 0.7, function()
				st.sp = 1
				S.anim(0.7, function(a)
					st.wrap = math.floor(a * 12 + 0.5)
				end)
			end },
			{ 1.1, function()
				S.warn(P, 3.5, 1.3, c)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "AVVOLTO!", c = THREAD, size = 0.9 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				S.fade(spool, 0.2)
				st.sp = 0
			end },
			{ 2.4, function()
				S.warn(P, 4, 0.6, c)
				S.say(T + UP * 5, "ECCOLI!", cD, 0.7)
				for i = 1, 5 do
					cookies[i].Transparency = 0
				end
				S.anim(0.4, function(a)
					st.ck = S.ease.out(a)
					st.ckr = 0.5 + 2.5 * a
				end)
				for i = 1, 12 do
					S.fade(threads[i], 0.3)
				end
			end },
			{ 3.0, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.ckr = 3 + 5 * a
				end)
				S.show("label", P + UP * 6, { tx = "CRUNCH!", c = cD, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cD, c2 = cW, n = 10 })
				S.hit(u, P, 4, 7 * k, { knock = 26, up = 10, fx = item.fx, bag = bag })
			end },
			{ 3.3, function()
				st.on = false
				for _, p in ipairs({ box, band, lid, flake, cookies[1], cookies[2], cookies[3], cookies[4], cookies[5] }) do
					S.fade(p, 0.3)
				end
			end },
		})
		-- i tre bottoni saltano fuori dalla scatola uno dopo l'altro
		for n = 1, 3 do
			G.after(1.5 + n * 0.25, function()
				if not (u.alive and box.Parent) then
					return
				end
				local b = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.1, 1.1), color = (n == 2) and cW or cR, life = 1 })
				S.fly(b, T + UP * 2, P + UP * 1.5, 0.25, 3, function()
					S.show("label", P + UP * (4 + n * 0.5), { tx = "TIC!", c = cW, size = 0.7 })
					S.hit(u, P, 3.5, 2 * k, { knock = 4, fx = item.fx, bag = bag })
					S.fade(b, 0.2)
				end, 2)
			end, "biscottini bottone")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.tinT or 0) then
				return
			end
			w.tinT = G.now() + 3.6
			G.after(0.1, function()
				tin(ps, item, w)
			end, "biscottini_natale")
		end,
	}
end
