-- MICROEROE (stella K, summon): i cinque eroi grandi come un pollice pizzicano le caviglie come sempre.
-- Ogni tanto il capo grida "ARIETE!": tutti corrono a mettersi in fila e si caricano in spalla una MATITA
-- gialla gigante (per loro), con la gomma rosa davanti. A terra si accende la corsia fino al nemico (l'avviso),
-- "AI POSTI... CARICA!": partono di corsa coi piedini a mille e gli danno una gommata negli stinchi, "TOC!".
-- Poi alzano le braccine tutti fieri: "EVVIVA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 70)
	local PENCIL = Color3.fromRGB(255, 200, 40)
	local ERASER = Color3.fromRGB(255, 140, 170)
	local BAND = Color3.fromRGB(180, 180, 190)
	local WOOD = Color3.fromRGB(235, 200, 150)
	local LEN = 6

	local function ram(me, t, rec)
		if rec.mBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 40, 40))
		rec.mBusy = true
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P - d * 12
		local crew = {}
		for _, h in ipairs(rec.units or {}) do
			if h.alive and h.model and h.model.Parent then
				crew[#crew + 1] = h
			end
		end
		local L = 2.8
		local rot = CFrame.Angles(0, math.pi / 2, 0)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(LEN, 0.8, 0.8), color = PENCIL, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.85, 0.85), color = BAND, mat = "Metal", life = L })
		local eraser = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.8, 0.8), color = ERASER, life = L })
		local tail = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 0.55, 0.55), color = WOOD, mat = "Wood", life = L })
		local lane = S.part({ size = Vector3.new(2.4, 0.15, 12), cf = CFrame.lookAt(S.ground((A + P) / 2) + UP * 0.08, S.ground(P) + UP * 0.08), color = c, neon = true, transp = 0.6, life = 1.6, shadow = false })
		-- st.base = punto a terra della gomma (davanti)
		local st = { base = A, bob = 0 }
		local function slot(i)
			local back = 1 + (i - 1) * (LEN - 1.5) / math.max(1, #crew - 1)
			local s = (i % 2 == 0) and 0.55 or -0.55
			return st.base - d * back + side * s
		end
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local y = 1.3 + math.abs(math.sin(tt * 20)) * 0.25 * st.bob
			local front = st.base + UP * y
			body.CFrame = CFrame.lookAt(front - d * (0.8 + LEN / 2), front) * rot
			band.CFrame = CFrame.lookAt(front - d * 0.6, front) * rot
			eraser.CFrame = CFrame.lookAt(front - d * 0.2, front + d) * rot
			tail.CFrame = CFrame.lookAt(front - d * (LEN + 1.1), front) * rot
			if st.bob > 0 then
				for i = 1, #crew do
					local h = crew[i]
					if h.alive then
						local p = slot(i)
						h.pos = Vector3.new(p.X, h.pos.Y, p.Z)
						h.facing = d
					end
				end
			end
			return true
		end, L)
		S.say(me.model, "ARIETE!", GOLD, 0.8)
		S.warn(P, 3, 1.5, c)
		for i = 1, #crew do
			local h = crew[i]
			S.hold(h, L)
			local from = h.pos
			local to = slot(i)
			to = Vector3.new(to.X, from.Y, to.Z)
			S.anim(0.5, function(x)
				if h.alive then
					h.pos = from:Lerp(to, x)
					h.facing = d
				end
			end)
		end
		local function arms(up)
			for i = 1, #crew do
				local h = crew[i]
				if h.alive and h.model then
					S.pose(h.model, "ArmL", up and CFrame.Angles(math.pi, 0, 0) or CFrame.new(), 0.15)
					S.pose(h.model, "ArmR", up and CFrame.Angles(math.pi, 0, 0) or CFrame.new(), 0.15)
				end
			end
		end
		arms(true)
		S.seq({
			{ 0.55, function()
				if S.alive(rec) then
					S.show("label", A + UP * 4, { tx = "AI POSTI...", c = GOLD, size = 0.8 })
				end
			end },
			{ 0.9, function()
				if not S.alive(rec) then
					return
				end
				S.say(me.model, "CARICA!", c, 0.6)
				st.bob = 1
				local seen = {}
				local last = st.base
				local stop = P + d * 0.5
				S.anim(0.5, function(a)
					st.base = A:Lerp(stop, a * a)
					if S.alive(rec) and me.alive then
						S.sweep(me, last + UP * 1.3, st.base + UP * 1.3, 2.4, 8 * k, { knock = 34, up = 10, stun = 0.4, fx = item.fx, bag = rec }, seen)
					end
					last = st.base
				end)
			end },
			{ 1.4, function()
				st.bob = 0
				S.fade(lane, 0.2)
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TOC!", c = ERASER, size = 1.3 })
				S.show("props", P + UP, { mode = "cube", c = ERASER, c2 = PENCIL, n = 8, size = 0.3 })
				S.shake(P, 0.4)
				local from = st.base
				S.anim(0.3, function(a)
					st.base = from - d * 1.5 * math.sin(a * math.pi * 0.5)
				end)
			end },
			{ 1.8, function()
				if not S.alive(rec) then
					return
				end
				arms(true)
				S.show("label", P - d * 4 + UP * 4, { tx = "EVVIVA!", c = GOLD, size = 1 })
				S.show("confetti", P - d * 4 + UP * 2, { c = c, c2 = GOLD, n = 12 })
				for _, p in ipairs({ body, band, eraser, tail }) do
					S.fade(p, 0.6)
				end
			end },
			{ 2.6, function()
				arms(false)
				rec.mBusy = nil
				for i = 1, #crew do
					S.release(crew[i])
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.mN = (rec.mN or 0) + 1
			if rec.mN ~= 1 then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return ram(me, t, rec)
				end,
			}
		end,
	}
end
