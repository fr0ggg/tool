-- PEPE DI SICHUAN (stella T, trap): i granelli che intorpidiscono chi li pesta restano. In piu' accanto al
-- nemico rotola un GRANELLO gigante dalla buccia rossiccia che comincia a ronzare, "bzz...": trema, si
-- schiaccia e si allunga come una gelatina, e attorno a lui sei granellini ballano tutti storti (il cerchio
-- e' l'avviso). "BZZZZ!": chi e' dentro si sente le labbra e le gambe che frizzano e resta lento e
-- intontito. Poi il granello si allunga come una molla e fa "BZZ-OING!": salta e sbalza tutti in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HUSK = Color3.fromRGB(150, 45, 35)
	local BROWN = Color3.fromRGB(95, 55, 35)
	local N = 6

	-- formicolio si', scosse no: niente effetti elettrici, la trappola normale diventa "intorpidente"
	local function numb(item)
		local c = {}
		for key, v in pairs(item) do
			c[key] = v
		end
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "shock" and name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		c.fx = fx
		local p = {}
		for key, v in pairs(item.p or {}) do
			p[key] = v
		end
		if p.mode == "shock" then
			p.mode = "spikes"
		end
		c.p = p
		return c
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local soft = numb(item)
			pcall(S.base, u, soft, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cH = item.colors[1] or HUSK
				local cB = item.colors[2] or BROWN
				local c = G.fxColor(soft.fx, cH)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = P - d * 3.2
				local L = 3.4
				local corn = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cH, mat = "Slate", life = L })
				local seam = S.part({ size = Vector3.new(0.25, 3.1, 3.1), color = cB, life = L })
				local mini = {}
				for i = 1, N do
					mini[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (i % 2 == 0) and cB or cH, life = L })
				end
				-- j: quanto trema; sq: schiacciata (+) o allungata (-); y: salto
				local st = { j = 0.2, sq = 0, y = 0, spread = 4.5, roll = 1 }
				S.loop(function(dt, t)
					if not corn.Parent then
						return false
					end
					local w = math.sin(t * 38) * 0.18 * st.j
					local sy = math.max(0.4, 1 - st.sq - w)
					local sx = 1 + st.sq * 0.5 + w
					local jit = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.5 * st.j
					local at = B - d * 7 * st.roll + UP * (1.5 * sy + st.y) + jit
					corn.Size = Vector3.new(3 * sx, 3 * sy, 3 * sx)
					corn.CFrame = CFrame.new(at)
					seam.Size = Vector3.new(0.25, 3.1 * sy, 3.1 * sx)
					seam.CFrame = CFrame.lookAt(at, at + d) * CFrame.Angles(0, math.pi / 2, 0)
					for i = 1, N do
						local a = i * math.pi * 2 / N + t * 0.7
						local hop = math.abs(math.sin(t * 20 + i)) * 0.8 * st.j
						local r = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.6 * st.j
						mini[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.spread + UP * (0.45 + hop) + r)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.roll = 1 - S.ease.out(a)
				end)
				S.say(B + UP * 4, "bzz...", cB, 0.6)
				S.warn(P, 4.5, 1.0, c)
				S.anim(1.0, function(a)
					st.j = 0.2 + 1.3 * a
				end)
				S.seq({
					{ 0.5, function()
						S.show("label", B + UP * 5, { tx = "bzzZZZ...", c = cH, size = 0.9 })
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BZZZZ!", c = cH, size = 1.2 })
						local _, list = S.hit(u, P, 4.5, 5 * k, { knock = 0, slow = 2, fx = soft.fx, bag = rec })
						for _, o in ipairs(list or {}) do
							S.status(o.u, "confuse", 1.2, 1, u)
							S.show("glyphs", o.u, { tx = "z", c = cH, n = 5, mode = "orbit", dur = 1.2 })
							S.show("label", G.pos(o.u) + UP * 5, { tx = "MI FRIZZANO LE LABBRA!", c = cB, size = 0.7 })
						end
					end },
					{ 1.3, function()
						S.anim(0.6, function(a)
							st.sq = 0.5 * a
						end)
						S.say(B + UP * 4, "BZZ...ZZ...", cB, 0.6)
						if e and e.alive and (G.pos(e) - P).Magnitude < 7 then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 5.5, 0.7, c)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.j = 0.3
						S.anim(0.45, function(a)
							st.sq = 0.5 - 1.1 * math.sin(a * math.pi)
							st.y = 5 * math.sin(a * math.pi)
							st.spread = 4.5 + 4 * a
						end)
						S.show("label", P + UP * 7, { tx = "BZZ-OING!", c = cH, size = 1.4 })
						S.show("ring", P + UP * 0.5, { c = cH, r = 6, dur = 0.4 })
						S.hit(u, P, 5.5, 8 * k, { knock = 10, up = 18, stun = 0.6, fx = soft.fx, bag = rec })
					end },
					{ 2.8, function()
						S.fade(corn, 0.4)
						S.fade(seam, 0.4)
						for i = 1, N do
							S.fade(mini[i], 0.4)
						end
					end },
				})
			end, "pepe di sichuan")
		end,
	}
end
