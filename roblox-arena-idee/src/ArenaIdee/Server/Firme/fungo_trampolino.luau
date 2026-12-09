-- FUNGO TRAMPOLINO (stella H, move): ci rimbalzi sopra e voli altissimo come sempre, ma il fungo resta
-- giu' e ti fa da guardia: saltella da solo verso il nemico per tre volte ("BOING!"). Dove atterrera'
-- si accende un cerchio, e a ogni atterraggio dal cappello parte un anello di spore che corre sul
-- terreno: chi non lo salta in tempo viene sbalzato. Il terzo salto e' il piu' grosso, poi si sgonfia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPORE = Color3.fromRGB(220, 170, 255)
	local CREAM = Color3.fromRGB(245, 230, 200)
	local WORDS = { "BOING!", "BOOING!", "BOOOING!!" }

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or SPORE)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local home = S.ground(G.pos(u))
		local face = S.dir(u, ps.aim)
		local shroom = S.model(item, { height = 4 * sz })
		S.remove(shroom, 4.4)
		S.place(shroom, S.face(home, face))
		S.grow(shroom, 0.3, 1, 0.3)
		S.say(shroom, "TOCCA A ME!", c, 0.7)
		local balls = {}
		for i = 1, 10 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, transp = 1, life = 4.4 })
		end
		local st = { pos = home }

		-- anello di spore che corre sul terreno: colpisce solo chi e' a terra
		local function ring(L, R, dmg, up)
			local seen = {}
			S.show("ring", L, { c = c, r = R })
			S.anim(0.6, function(a)
				local r = 1.5 + (R - 1.5) * a
				for i = 1, 10 do
					local ang = i * math.pi / 5 + a
					balls[i].Transparency = 0.1 + 0.6 * a
					balls[i].CFrame = CFrame.new(L + Vector3.new(math.cos(ang) * r, 0.6, math.sin(ang) * r))
				end
				if not u.alive then
					return
				end
				local list = S.targets(u.team, L, r + 2)
				for i = 1, #list do
					local t = list[i].u
					local tp = G.pos(t)
					local flat = Vector3.new(tp.X - L.X, 0, tp.Z - L.Z).Magnitude
					if not seen[t] and flat >= r - 2.5 and tp.Y - L.Y < 5 then
						seen[t] = true
						S.hitOne(u, t, dmg, { knock = 25, up = up, fx = item.fx, bag = bag })
					end
				end
			end, function()
				for i = 1, 10 do
					balls[i].Transparency = 1
				end
			end)
		end

		local function hop(n)
			if not (shroom.Parent and u.alive) then
				return
			end
			local e = G.nearestEnemy(u.team, st.pos, 45)
			local L
			if e then
				local ep = S.ground(G.pos(e))
				local gap = (ep - st.pos).Magnitude
				L = S.ground(st.pos + G.flatDir(st.pos, ep) * math.clamp(gap - 5, 0, 18))
			else
				L = S.ground(st.pos + face * 8)
			end
			local R = (n == 3) and 13 or 10
			S.warn(L, R, 0.6, c)
			local from = st.pos
			S.anim(0.6, function(a)
				if shroom.Parent then
					local p = from:Lerp(L, a) + UP * (9 * 4 * a * (1 - a))
					S.place(shroom, S.face(p, face) * CFrame.Angles(0, a * math.pi * 2, 0))
				end
			end, function()
				st.pos = L
				if not (shroom.Parent and u.alive) then
					return
				end
				S.show("label", L + UP * 6, { tx = WORDS[n], c = c, size = 0.8 + n * 0.2 })
				S.fx("jump", { pos = L, c = c })
				S.shake(L, (n == 3) and 1.2 or 0.6)
				ring(L, R, ((n == 3) and 6 or 4) * k, (n == 3) and 25 or 10)
			end)
		end

		S.seq({
			{ 0.3, function() hop(1) end },
			{ 1.3, function() hop(2) end },
			{ 2.3, function() hop(3) end },
			{ 3.6, function()
				if shroom.Parent then
					S.say(shroom, "PFFF...", CREAM, 0.6)
					S.fx("poof", { pos = st.pos + UP * 2, r = 3, c = c })
					S.fade(shroom, 0.5)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
