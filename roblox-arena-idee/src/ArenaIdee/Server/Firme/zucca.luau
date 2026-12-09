-- ZUCCA (stella C, carrozza): la carrozza di zucca carica come sempre, ma ogni tanto si ferma, si
-- illumina e ride "IH IH IH!": il tetto si apre e ne salta fuori una zucchetta con la faccia intagliata
-- che brilla. A terra si accende la corsia: la zucchetta ROTOLA sul nemico travolgendo chi trova,
-- poi si gonfia ("PRONTI?") e scoppia in una pioggia di semi e scintille. SPLAT!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local GREEN = Color3.fromRGB(40, 110, 40)
	local GLOW = Color3.fromRGB(255, 230, 80)
	local SEED = Color3.fromRGB(245, 235, 200)

	-- zucchetta: palla + gambo + occhi e bocca luminosi (si muovono insieme)
	local function lantern(c, d, life)
		local z = {}
		z.d = d
		z.ball = S.part({ size = Vector3.new(d, d * 0.85, d), shape = "Ball", color = c, life = life })
		z.parts = {
			{ S.part({ size = Vector3.new(0.3, 0.7, 0.3), color = GREEN, life = life }), CFrame.new(0, d * 0.45, 0) },
			{ S.part({ size = Vector3.new(0.45, 0.45, 0.1), color = GLOW, neon = true, life = life }), CFrame.new(-d * 0.18, d * 0.12, -d * 0.44) * CFrame.Angles(0, 0, math.rad(45)) },
			{ S.part({ size = Vector3.new(0.45, 0.45, 0.1), color = GLOW, neon = true, life = life }), CFrame.new(d * 0.18, d * 0.12, -d * 0.44) * CFrame.Angles(0, 0, math.rad(45)) },
			{ S.part({ size = Vector3.new(d * 0.5, 0.25, 0.1), color = GLOW, neon = true, life = life }), CFrame.new(0, -d * 0.15, -d * 0.43) },
		}
		return z
	end
	local function placeZ(z, cf)
		if z.ball.Parent then
			z.ball.CFrame = cf
		end
		for _, e in ipairs(z.parts) do
			if e[1].Parent then
				e[1].CFrame = cf * e[2]
			end
		end
	end
	local function removeZ(z)
		S.remove(z.ball)
		for _, e in ipairs(z.parts) do
			S.remove(e[1])
		end
	end

	local function prank(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or ORANGE
		local fxc = G.fxColor(item.fx, GLOW)
		S.hold(me, 3.4)
		local h = S.height(model)
		local d = 2.6 * math.max(1, math.sqrt(item.size or 1))

		-- 1) si illumina e ride, il tetto si apre
		S.say(model, "IH IH IH!", GLOW, 0.9)
		S.show("tint", model, { c = GLOW, dur = 0.9 })
		local lid = S.lid(model, { size = Vector3.new(2.4, 0.4, 2.4), pos = Vector3.new(0, h, 0), color = GREEN })
		lid:open(0.3, 120)

		local top = S.cf(model).Position + UP * (h + 1)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		local start = S.ground(me.pos + dir * 5)
		local finish = S.ground(tp + dir * 3)
		local len = math.max(4, (finish - start).Magnitude)
		local z = lantern(c, d, 4)
		placeZ(z, S.face(top, dir))

		-- 2) salta fuori e atterra davanti; la corsia si accende
		S.anim(0.5, function(a)
			local p = top:Lerp(start + UP * (d / 2), a) + UP * math.sin(a * math.pi) * 5
			placeZ(z, S.face(p, dir) * CFrame.Angles(0, a * math.pi * 2, 0))
		end)
		for i = 0, 3 do
			S.warn(S.ground(start + dir * (len * i / 3)), 2.4, 0.8, fxc)
		end

		S.seq({
			{ 0.9, function()
				if lid.part.Parent then
					lid:close(0.3)
				end
				if not S.alive(rec) then
					removeZ(z)
					return
				end
				-- 3) rotola sul nemico
				local seen = {}
				local prev = start + UP * (d / 2)
				local side = Vector3.new(-dir.Z, 0, dir.X)
				S.anim(0.9, function(a)
					local p = start:Lerp(finish, a) + UP * (d / 2)
					local roll = CFrame.fromAxisAngle(side, -a * len / (d / 2))
					placeZ(z, CFrame.new(p) * roll * S.face(Vector3.new(), dir))
					S.sweep(me, prev, p, d / 2, 6 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
					prev = p
				end)
			end },
			{ 1.85, function()
				if not S.alive(rec) then
					removeZ(z)
					return
				end
				-- 4) si gonfia: avviso dello scoppio
				local p = finish + UP * (d / 2)
				placeZ(z, S.face(p, -dir))
				S.say(p + UP * d, "PRONTI?", GLOW, 0.6)
				S.warn(finish, 6, 0.65, fxc)
				S.anim(0.6, function(a)
					if z.ball.Parent then
						local s = 1 + a * 0.6 + math.sin(a * 30) * 0.06
						z.ball.Size = Vector3.new(d, d * 0.85, d) * s
					end
				end)
			end },
			{ 2.5, function()
				local p = finish + UP * (d / 2)
				removeZ(z)
				if not S.alive(rec) then
					return
				end
				-- 5) SPLAT: semi e scintille
				S.boom(me, finish + UP, 6, 9 * k, { knock = 45, fx = item.fx, bag = rec, c = c })
				S.show("label", p + UP * 3, { tx = "SPLAT!", c = c })
				S.show("sparkle", p, { c = GLOW, n = 12 })
				S.show("props", p, { c = c, c2 = GREEN, n = 6, mode = "ball" })
				for i = 1, 8 do
					local s = S.part({ size = Vector3.new(0.35, 0.12, 0.55), color = SEED, life = 1.6 })
					local ang = i / 8 * math.pi * 2
					local to = S.ground(finish + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (4 + math.random() * 4))
					S.fly(s, p, to + UP * 0.1, 0.55, 4, function()
						S.fade(s, 0.6)
					end, 2)
				end
				if me.alive and me.model and me.model.Parent then
					S.say(me.model, "IH IH!", GLOW, 0.7)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 3,
				fn = function(me, t)
					return prank(me, t, rec)
				end,
			}
		end,
	}
end
