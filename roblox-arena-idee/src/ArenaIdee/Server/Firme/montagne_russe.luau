-- MONTAGNE RUSSE (stella D): il carrello si costruisce i binari da solo. Davanti a lui spuntano in aria
-- traversine colorate una dopo l'altra, una salita verso il nemico con un pilone sotto. Il carrello sale
-- piano "TIC... TIC... TIC...", si ferma in cima e la discesa si accende (binari luminosi fino a terra
-- e cerchio d'arrivo = avviso). Poi "WHEEE!" giu' in picchiata: chi e' sotto fa il giro della morte in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(180, 185, 195)

	local function beam(a, b, color, neon, life)
		local len = (b - a).Magnitude
		return S.part({ size = Vector3.new(1.8, 0.35, len + 0.4), cf = CFrame.lookAt((a + b) / 2, b), color = color, neon = neon, life = life })
	end

	local function coaster(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local c1 = cols[1] or Color3.fromRGB(230, 50, 50)
		local c2 = cols[2] or Color3.fromRGB(255, 210, 60)
		local c = G.fxColor(item.fx, c2)
		S.hold(me, 3.6)
		local start = S.ground(me.pos)
		local dir = G.flatDir(start, G.pos(t))
		me.facing = dir
		local dist = math.clamp((Vector3.new(G.pos(t).X, start.Y, G.pos(t).Z) - start).Magnitude, 8, 26)
		local topH = 10
		local peak = S.ground(start + dir * dist * 0.45)
		local function climbAt(a)
			return start:Lerp(peak, a) + UP * (topH * S.ease.inOut(a))
		end
		-- 1) i binari si costruiscono in aria (una traversina alla volta)
		S.say(model, "SI PARTE!", c2, 0.8)
		local n = 5
		for i = 1, n do
			S.seq({ { 0.1 * i, function()
				if not S.alive(rec) then
					return
				end
				local a, b = climbAt((i - 1) / n), climbAt(i / n)
				beam(a, b, (i % 2 == 0) and c1 or c2, false, 3.8)
				S.fx("build", { pos = b, r = 1.2, c = STEEL })
			end } })
		end
		S.part({ shape = "Cylinder", size = Vector3.new(topH, 0.8, 0.8), cf = CFrame.new(peak + UP * topH * 0.5) * CFrame.Angles(0, 0, math.pi / 2), color = STEEL, mat = "Metal", life = 3.8 })
		-- 2) salita lenta col tic-tic della catena
		local nextTic = 0
		S.seq({ { 0.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.anim(1.3, function(a)
				if not me.alive then
					return
				end
				local p = climbAt(a)
				me.pos = Vector3.new(p.X, start.Y, p.Z)
				me.hover = p.Y - start.Y
				me.facing = dir
				if a >= nextTic then
					nextTic = a + 0.3
					S.show("label", p + UP * 3, { tx = "TIC", c = STEEL, size = 0.5 })
				end
			end, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					return
				end
				-- 3) in cima: la discesa si accende fino al nemico (bloccata qui)
				local land = S.ground(G.pos(t))
				local top = peak + UP * topH
				local mid = top:Lerp(land, 0.5) + UP * 1.5
				beam(top, mid, c, true, 1.6)
				beam(mid, land + UP * 0.3, c, true, 1.6)
				S.warn(land, 4, 0.65, c)
				S.say(model, "OH OH...", c1, 0.6)
				S.seq({ { 0.65, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.say(model, "WHEEE!", c2, 0.9)
					S.anim(0.3, function(a)
						if me.alive then
							local e = a * a
							local p = top:Lerp(land, e)
							me.pos = Vector3.new(p.X, land.Y, p.Z)
							me.hover = math.max(0, topH * (1 - e))
						end
					end, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						me.hover = 0
						S.shake(land, 1.4)
						S.fx("quake", { pos = land, r = 5 })
						local hits, list = S.hit(me, land, 4, 12 * k, { knock = 20, up = 50, fx = item.fx, bag = rec })
						for i = 1, #list do
							G.knock(list[i].u, dir * 45 + UP * 70)
							S.show("label", list[i].u, { tx = "GIRO DELLA MORTE!", c = c2 })
						end
						if hits > 0 then
							S.show("confetti", land + UP * 3, { c = c1, c2 = c2, n = 16 })
						end
					end)
				end } })
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3.6,
				fn = function(me, t)
					return coaster(me, t, rec)
				end,
			}
		end,
	}
end
