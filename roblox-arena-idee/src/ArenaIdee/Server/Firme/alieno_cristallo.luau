-- ALIENO DI CRISTALLO (stella L, summon): la creatura di cristallo spara le sue schegge come sempre. Ogni
-- tanto pero' fa "CRIIIC...": si stacca dalla schiena le due GRANDI PLACCHE di cristallo, che hanno gli
-- occhi e un'aria preoccupata ("OH NO!"). Le placche volano ai due lati del nemico, tremano e tra loro si
-- accende un filo di luce (il cerchio e' l'avviso)... poi si richiudono di scatto come due piatti della
-- banda: "DIIIN!", il nemico resta stordito con la testa che suona e le placche tornano a casa: "COME NUOVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(110, 230, 255)
	local VIOLA = Color3.fromRGB(170, 110, 255)

	local function clap(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or CYAN
		local c2 = item.colors[2] or VIOLA
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(target))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		S.hold(me, 2.4)
		for q = 0, 16 do
			G.after(q * 0.1, function()
				local o = S.owner(rec)
				G.report("DBG", string.format("%.1f t=%s o=%s", q * 0.1, tostring(G.pos(target)), tostring(o and G.pos(o))))
			end, "dbg")
		end
		S.say(me.model, "CRIIIC...", c, 0.7)
		S.show("sparkle", me.model, { c = c, n = 6 })
		local halves = {}
		for i = 1, 2 do
			local sg = (i == 1) and 1 or -1
			local plate = S.part({ shape = "Wedge", size = Vector3.new(0.9, 5, 3.4), color = (i == 1) and c1 or c2, mat = "Glass", transp = 0.15, life = L })
			local eye = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.new(1, 1, 1), life = L })
			local pupil = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.new(0.1, 0.1, 0.15), life = L })
			halves[i] = { plate = plate, eye = eye, pupil = pupil, sg = sg, pos = me.pos + UP * 3, gap = 6, shake = 0 }
		end
		local line = S.part({ size = Vector3.new(0.15, 0.15, 1), color = c, neon = true, transp = 1, life = L })
		local st = { on = false }
		S.loop(function(dt, t)
			if not halves[1].plate.Parent then
				return false
			end
			for i = 1, 2 do
				local h = halves[i]
				local wob = math.sin(t * 40) * 0.25 * h.shake
				local cf = CFrame.lookAt(h.pos, h.pos + d) * CFrame.Angles(0, (h.sg > 0) and 0 or math.pi, wob)
				h.plate.CFrame = cf
				h.eye.CFrame = h.plate.CFrame * CFrame.new(-0.5 * 1, 1, 0)
				h.pupil.CFrame = h.eye.CFrame * CFrame.new(-0.35, 0, 0)
			end
			if st.on then
				local a, b = halves[1].pos, halves[2].pos
				line.Transparency = 0.3 + math.sin(t * 30) * 0.2
				line.Size = Vector3.new(0.15, 0.15, math.max(0.2, (b - a).Magnitude))
				line.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			return S.alive(rec)
		end, L)
		-- volano ai lati del nemico
		G.after(0.2, function()
			if not S.alive(rec) then
				return
			end
			S.say(halves[1].plate, "OH NO!", c, 0.6)
			for i = 1, 2 do
				local h = halves[i]
				local from = h.pos
				local to = P + side * (6 * h.sg) + UP * 2.5
				S.anim(0.4, function(a)
					h.pos = from:Lerp(to, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
				end)
			end
		end, "cristallo volo")
		G.after(0.55, function()
			halves[1].shake = 1
			halves[2].shake = 1
		end, "cristallo brivido")
		G.after(0.9, function()
			if not S.alive(rec) then
				return
			end
			-- mira bloccata qui: da ora il cerchio resta fermo
			P = S.ground(target.alive and G.pos(target) or P)
			S.warn(P, 4, 0.6, c)
			for i = 1, 2 do
				local h = halves[i]
				local from = h.pos
				local to = P + side * (6 * h.sg) + UP * 2.5
				S.anim(0.15, function(a)
					h.pos = from:Lerp(to, a)
				end)
			end
			st.on = true
			halves[1].shake = 1
			halves[2].shake = 1
			S.show("glyphs", P + UP * 4, { tx = "!", c = c, n = 3 })
		end, "cristallo trema")
		-- DIIIN!
		G.after(1.38, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			st.on = false
			line.Transparency = 1
			for i = 1, 2 do
				local h = halves[i]
				h.shake = 0
				local from = h.pos
				local to = P + side * (0.9 * h.sg) + UP * 2.5
				S.anim(0.12, function(a)
					h.pos = from:Lerp(to, a * a)
				end)
			end
			G.after(0.12, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "DIIIN!", c = c, size = 1.5 })
				S.show("ring", P + UP * 2.5, { c = c, r = 7, n = 4 })
				S.show("glyphs", P + UP * 5, { tx = "~", c = c2, n = 5 })
				S.flash(P + UP * 2.5, c, 6)
				local _, list = S.hit(u, P, 4, 10 * k, { knock = 6, up = 8, stun = 0.9, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "@", c = c, n = 3 })
				end
			end, "cristallo colpo")
		end, "cristallo chiude")
		-- tornano a casa
		G.after(2.0, function()
			for i = 1, 2 do
				local h = halves[i]
				local from = h.pos
				S.anim(0.5, function(a)
					local home = me.alive and (me.pos + UP * 3) or from
					h.pos = from:Lerp(home, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 2
				end, function()
					S.fade(h.plate, 0.2)
					S.fade(h.eye, 0.2)
					S.fade(h.pupil, 0.2)
				end)
			end
			if me.alive and me.model then
				S.say(me.model, "COME NUOVO!", c, 0.8)
			end
		end, "cristallo ritorno")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 38,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return clap(me, t, rec)
				end,
			}
		end,
	}
end
