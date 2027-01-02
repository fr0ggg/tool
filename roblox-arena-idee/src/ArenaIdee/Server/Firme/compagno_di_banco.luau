-- COMPAGNO DI BANCO (stella R, summon): il compagno che ti copre con le palline di carta resta. Ogni tanto pero'
-- ti presta il suo TEMPERINO gigante: lo pianta accanto al nemico, ci infila una matita enorme e gira la
-- manovella, "GRR GRR!". Il truciolo a fisarmonica esce colorato e gira attorno al nemico in un anello (e'
-- l'avviso), poi si stringe: "TRUCIOLO!". Ma tempera troppo: la matita diventa un mozzicone, "OPS, TROPPO!",
-- e schizza fuori come un tappo dritto in testa al nemico: "PING!". "SCUSA... TE NE PRESTO UN'ALTRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(190, 195, 205)
	local PENCIL = Color3.fromRGB(250, 200, 40)
	local WOODC = Color3.fromRGB(235, 200, 150)
	local LEAD = Color3.fromRGB(50, 50, 60)

	local function sharpen(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(60, 90, 200)
		local cB = item.colors[2] or Color3.fromRGB(220, 60, 60)
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 4.5 + UP * 1.2
		local L = 3
		S.hold(me, 3)
		me.facing = d
		local body = S.part({ size = Vector3.new(1.8, 1.8, 1.8), color = cA, mat = "Metal", life = L })
		local blade = S.part({ size = Vector3.new(1.9, 0.15, 0.9), color = METAL, mat = "Metal", life = L })
		local pen = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.9, 0.9), color = PENCIL, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = WOODC, life = L })
		local lead = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = LEAD, life = L })
		local curls = {}
		for i = 1, 8 do
			curls[i] = S.part({ size = Vector3.new(1.4, 0.5, 0.12), color = (i % 2 == 0) and cB or WOODC, mat = "Wood", transp = 1, life = L })
		end
		-- la matita entra dal lato del nemico verso l'esterno (asse lungo "side")
		local st = { len = 5, spin = 0, r = 6.5, ring = false, y = 8 }
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local B = Q + UP * st.y
			body.CFrame = CFrame.lookAt(B, B + d)
			blade.CFrame = CFrame.lookAt(B + UP * 0.95, B + UP * 0.95 + d)
			if pen.Parent and not st.fly then
				local mid = B + side * (0.9 + st.len / 2)
				pen.Size = Vector3.new(st.len, 0.9, 0.9)
				pen.CFrame = CFrame.lookAt(mid, mid + d) * CFrame.Angles(st.spin, 0, 0)
				tip.CFrame = CFrame.new(B + side * 0.6)
				lead.CFrame = CFrame.new(B + side * 0.25)
			end
			for i = 1, 8 do
				if st.ring then
					local a = tt * 3 + i * (math.pi * 2 / 8)
					local o = Vector3.new(math.cos(a), 0, math.sin(a))
					local p = P + o * st.r + UP * (1 + 0.4 * math.sin(tt * 8 + i))
					curls[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-o.Z, 0, o.X)) * CFrame.Angles(0, 0, 0.4)
					curls[i].Transparency = 0
				end
			end
			return me.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = 8 * (1 - S.ease.out(a))
		end, function()
			S.fx("thud", { pos = S.ground(Q), r = 2 })
		end)
		S.say(me.model, "TI PRESTO IL TEMPERINO!", cA, 0.8)
		if me.model then
			S.pose(me.model, "ArmR", CFrame.Angles(-1.3, 0, 0), 0.25)
		end
		S.seq({
			{ 0.35, function()
				S.show("label", Q + UP * 3, { tx = "GRR GRR!", c = cB, size = 0.9 })
				st.ring = true
				S.warn(P, 6, 0.8, c)
				S.anim(1.3, function(a, dt2)
					st.spin = st.spin + (dt2 or 0.03) * 18
					st.len = 5 - 3.8 * a
				end)
			end },
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.2, function(a)
					st.r = 6.5 - 4 * a
				end)
				S.show("label", P + UP * 5, { tx = "TRUCIOLO!", c = cB, size = 1 })
				S.hit(me, P, 6, 4 * k, { knock = 2, slow = 1.2, fx = item.fx, bag = rec })
			end },
			{ 1.5, function()
				S.say(Q + UP * 2, "OPS, TROPPO!", cB, 0.7)
				S.warn(P, 2.8, 0.65, c)
				for i = 1, 8 do
					S.fade(curls[i], 0.4)
				end
			end },
			{ 2.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = pen.Position
				st.fly = true
				S.fade(tip, 0.1)
				S.fade(lead, 0.1)
				S.fly(pen, from, P + UP * 2.5, 0.22, 2.5, function()
					S.show("label", P + UP * 6, { tx = "PING!", c = PENCIL, size = 1.3 })
					S.show("sparkle", P + UP * 3, { c = PENCIL, n = 6 })
					S.hit(me, P, 2.8, 7 * k, { knock = 14, up = 10, stun = 0.5, fx = item.fx, bag = rec })
					S.fade(pen, 0.3)
				end, 3)
			end },
			{ 2.6, function()
				if me.alive then
					S.say(me.model, "SCUSA... TE NE PRESTO UN'ALTRA!", cA, 0.8)
				end
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmR", CFrame.new(), 0.2)
				end
				S.fade(body, 0.3)
				S.fade(blade, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3,
				fn = function(me, t)
					return sharpen(me, t, rec)
				end,
			}
		end,
	}
end
