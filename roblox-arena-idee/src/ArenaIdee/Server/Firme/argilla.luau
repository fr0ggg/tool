-- ARGILLA (stella J, summon): l'omino d'argilla incassa i colpi come sempre. Ogni tanto pero' fa il
-- VASAIO: allunga le braccia, "MODELLIAMO!", e sotto il nemico compare un tornio di legno che gira (il
-- cerchio e' l'avviso). Attorno a lui sale un vaso d'argilla che lo chiude e lo rallenta: "VASO!".
-- Poi l'omino alza le braccia, "IN FORNO? NO... CRACK!": il vaso si spacca e i cocci schizzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(190, 110, 70)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local DARK = Color3.fromRGB(80, 55, 35)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local N = 8

	local function potter(me, t, rec)
		if me.tornio or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.tornio = true
		S.hold(me, 2.8)
		local item = rec.item
		local k = S.mul(item)
		local clay = item.colors[1] or CLAY
		local c = G.fxColor(item.fx, clay)
		local R = 4 * math.clamp(item.size or 1, 0.8, 1.3)
		local P = S.ground(G.pos(t))
		local st = { ang = 0, spd = 2, h = 0.1 }
		local gone = {}
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2 * R + 2, 2 * R + 2), color = WOOD, mat = "Wood", life = 3 })
		local stripe = S.part({ size = Vector3.new(0.7, 0.1, R), color = DARK, life = 3 })
		local segs = {}
		local w = 2 * R * math.sin(math.pi / N) * 1.2
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(w, 0.2, 0.9), color = clay, mat = "Slate", life = 3 })
		end
		S.loop(function(dt)
			if not disc.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local spin = CFrame.new(P + UP * 0.3) * CFrame.Angles(0, st.ang, 0)
			disc.CFrame = spin * FLAT
			stripe.CFrame = spin * CFrame.new(0, 0.33, R / 2)
			for i = 1, N do
				local s = segs[i]
				if s.Parent and not gone[i] then
					local a = st.ang * 0.5 + i * math.pi * 2 / N
					local v = Vector3.new(math.cos(a), 0, math.sin(a))
					local bulge = 1 + 0.12 * math.sin(math.min(1, st.h / 5) * math.pi)
					local q = P + v * R * bulge + UP * (0.6 + st.h / 2)
					s.Size = Vector3.new(w * bulge, st.h, 0.9)
					s.CFrame = CFrame.lookAt(q, q + v)
				end
			end
			return S.alive(rec)
		end, 3)
		S.say(me.model, "MODELLIAMO!", c, 0.8)
		S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
		S.warn(P, R, 1, c)
		S.anim(1, function(a)
			st.h = 0.1 + 4.9 * S.ease.out(a)
			st.spd = 2 + 8 * a
		end)
		S.seq({
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "VASO!", c = c, size = 1.1 })
				S.hit(me, P, R, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-170), 0, 0), 0.3)
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-170), 0, 0), 0.3)
				S.say(me.model, "IN FORNO? NO... CRACK!", c, 0.8)
				S.warn(P, R + 1, 0.7, c)
				st.spd = 16
			end },
			-- il vaso si spacca
			{ 1.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "CRAAACK!", c = c, size = 1.3 })
				S.shake(P, 1)
				for i = 1, N do
					local s = segs[i]
					if s.Parent then
						gone[i] = true
						local v = G.flatDir(P, s.Position)
						S.fly(s, s.Position, S.ground(s.Position + v * 8) + UP * 0.5, 0.5, 4, nil, 1)
						S.fade(s, 0.7)
					end
				end
				S.show("props", P + UP * 2, { mode = "wedge", c = clay, n = 8, size = 0.5 })
				S.hit(me, P, R + 1, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = rec })
				S.fade(disc, 0.5)
				S.fade(stripe, 0.5)
			end },
			{ 2.4, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmL", CFrame.new(), 0.3)
					S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				end
				me.tornio = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.argN = (rec.argN or 0) + 1
			u.special = {
				every = 8,
				range = 32,
				pause = 2.6,
				next = G.now() + 0.5 + (rec.argN - 1) * 3,
				fn = function(me, t)
					return potter(me, t, rec)
				end,
			}
		end,
	}
end
