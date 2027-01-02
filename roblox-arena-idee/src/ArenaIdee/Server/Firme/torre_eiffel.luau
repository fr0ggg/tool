-- TORRE EIFFEL (stella B): accanto a te la torre trema e la strappi dal terreno ("HOPPLA'!"). La giri in
-- orizzontale e la usi come una mazza gigante: attorno a te si segna il cerchio e fai due giri completi,
-- colpendo chi sta nel raggio (una volta per giro). Poi la sollevi in verticale a punta in giu' sopra il
-- nemico piu' vicino (cerchio a terra) e la pianti come un chiodo: "KLANG!" e un'onda d'urto ad anello.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(170, 120, 70)
	local SPARK = Color3.fromRGB(255, 220, 140)

	local function yawOf(d)
		return math.atan2(-d.X, -d.Z)
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local c = G.fxColor(item.fx, item.colors[1] or BRONZE)
		local L = math.clamp(14 * sz, 11, 22)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local start = S.ground(G.pos(u) + side * 4)

		local tower = S.model(item, { height = L })
		rec.model = tower
		S.place(tower, S.face(start, dir) * CFrame.new(0, -L, 0))

		-- 1) strappata dal terreno
		S.fx("uproot", { pos = start, r = 4 })
		S.say(u.model, "HOPPLA'!", c, 0.8)
		S.anim(0.6, function(a)
			if tower.Parent then
				local wob = (1 - a) * 0.4
				S.place(tower, S.face(start, dir) * CFrame.new((math.random() - 0.5) * wob, -L * (1 - S.ease.out(a)), (math.random() - 0.5) * wob))
			end
		end)

		-- posizione in mano: base vicino a te, punta in fuori, alla yaw data
		local yaw = yawOf(dir)
		local tilt = 0
		local function held()
			local me = (u.alive and u.root) and u.root.Position or start
			return CFrame.new(me + UP * 1.5) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(-tilt, 0, 0)
		end

		S.seq({
			-- 2) la gira in orizzontale (cerchio d'avviso attorno a te)
			{ 0.7, function()
				if not (tower.Parent and S.alive(rec) and u.alive) then
					return
				end
				S.warn(S.ground(G.pos(u)), L, 0.9, c)
				S.say(u.model, "OCCHIO ALLA TESTA!", c, 0.9)
				S.anim(0.6, function(a)
					if tower.Parent then
						tilt = (math.pi / 2) * S.ease.out(a)
						S.place(tower, held())
					end
				end)
			end },
			-- 3) due giri completi
			{ 1.6, function()
				if not (tower.Parent and S.alive(rec) and u.alive) then
					return
				end
				local seen = {}
				local lastTurn = 0
				local opts = { bag = rec, fx = item.fx, knock = 85 }
				local y0 = yaw
				S.say(u.model, "GIRAAA!", c, 1.2)
				S.anim(1.6, function(a)
					if not (tower.Parent and u.alive and u.root) then
						return
					end
					local ang = a * math.pi * 4
					local turn = math.floor(ang / (math.pi * 2))
					if turn ~= lastTurn then
						lastTurn = turn
						seen = {}
					end
					yaw = y0 + ang
					S.place(tower, held())
					local me = u.root.Position
					local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
					local list = G.targets(u.team, me, L + 1)
					for i = 1, #list do
						local o = list[i].u
						if not seen[o] then
							local d = G.flatDir(me, G.pos(o))
							if d:Dot(look) > 0.93 then
								seen[o] = true
								S.hitOne(u, o, 8 * k, opts)
								S.fx("hit", { pos = G.pos(o), c = SPARK })
								S.show("label", G.pos(o), { tx = "DONK!", c = SPARK })
							end
						end
					end
				end)
			end },
			-- 4) la solleva a punta in giu' sopra il nemico
			{ 3.3, function()
				if not (tower.Parent and S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 30)
				local nail = S.ground(t and G.pos(t) or (G.pos(u) + S.dir(u) * 10))
				local R = 9 * sz
				local from = S.cf(tower)
				local above = CFrame.new(nail + UP * (L + 8)) * CFrame.Angles(math.pi, 0, 0)
				S.warn(nail, R, 1.0, c)
				S.say(nail + UP * 3, "SOTTO!", c, 0.8)
				S.anim(0.6, function(a)
					if tower.Parent then
						S.place(tower, from:Lerp(above, S.ease.inOut(a)))
					end
				end)
				-- 5) giu' come un chiodo, onda d'urto
				S.seq({
					{ 1.0, function()
						if not (tower.Parent and S.alive(rec)) then
							return
						end
						local stuck = CFrame.new(nail + UP * (L * 0.85)) * CFrame.Angles(math.pi, 0, 0)
						S.anim(0.18, function(a)
							if tower.Parent then
								S.place(tower, above:Lerp(stuck, a * a))
							end
						end, function()
							if not S.alive(rec) then
								return
							end
							S.hit(u, nail, R, 13 * k, { bag = rec, fx = item.fx, knock = 75, up = 30 })
							S.fx("quake", { big = true, pos = nail, r = R * 1.5 })
							S.fx("crater", { pos = nail, r = 3 * sz })
							S.show("ring", nail, { c = SPARK, r = R * 1.4, dur = 0.6 })
							S.show("label", nail, { tx = "KLANG!", c = SPARK })
							S.shake(nail, 3)
						end)
					end },
					{ 2.6, function()
						if tower.Parent then
							S.fade(tower, 0.8)
						end
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7.5
			rec.expires = G.now() + 7.5
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
