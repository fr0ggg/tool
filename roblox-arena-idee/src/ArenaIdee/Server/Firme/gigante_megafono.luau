-- GIGANTE MEGAFONO (stella S, summon): il gigantone con la testa a megafono carica i nemici come sempre. In
-- piu' ogni tanto si piega, ficca il megafono per terra, "GLUB!", e ci urla DENTRO: il terreno si gonfia in
-- una gobba che corre sotto terra fino al nemico, tra sassi che saltano e una scia di crepe (il cerchio e'
-- l'avviso). Sotto di lui la gobba si ferma e trema... "BUUUOOOM!": la voce esce dal terreno come una fontana
-- di anelli e lo fa volare. Il gigante tira fuori la testa tutto impolverato: "...MI SENTITE?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(170, 90, 50)
	local DIRT = Color3.fromRGB(120, 95, 70)
	local CRACK = Color3.fromRGB(45, 35, 30)

	local function shout(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RUST
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		S.hold(me, 3)
		me.facing = d
		local L = 3
		local M = A + d * 4
		-- il megafono piantato per terra davanti al gigante (la bocca larga giu')
		local horn = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.2, 1.2), color = cR, mat = "Metal", life = L })
		local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.2, 3.2), color = cR, mat = "Metal", life = L })
		local hump = S.part({ shape = "Ball", size = Vector3.new(4, 3, 4), color = DIRT, mat = "Ground", life = L })
		local st = { sink = 0, hump = M - UP * 3, shake = 0 }
		S.loop(function(dt, tt)
			if not hump.Parent then
				return false
			end
			local hp = M + UP * (3.4 - st.sink)
			horn.CFrame = CFrame.new(hp + UP * 1.3) * CFrame.Angles(0, 0, math.pi / 2)
			bell.CFrame = CFrame.new(hp) * CFrame.Angles(0, 0, math.pi / 2)
			local wob = Vector3.new(math.sin(tt * 47), 0, math.cos(tt * 39)) * st.shake
			hump.CFrame = CFrame.new(st.hump + wob)
			return me.alive
		end, L)
		S.pose(me.model, "Head", CFrame.Angles(-1.1, 0, 0), 0.3)
		S.pose(me.model, "ArmL", CFrame.Angles(0.6, 0, 0), 0.3)
		S.pose(me.model, "ArmR", CFrame.Angles(0.6, 0, 0), 0.3)
		S.anim(0.3, function(a)
			st.sink = 3 * a
		end)
		S.say(me.model, "GLUB!", cR, 0.5)
		S.warn(P, 4.5, 1.6, c)
		local cracks = 0
		S.seq({
			{ 0.35, function()
				S.say(M + UP * 4, "BUUU...", c, 0.9)
				S.show("ring", M + UP * 0.3, { c = c, r = 3 })
				local from = M - UP * 0.8
				local to = P - UP * 0.8
				S.anim(0.85, function(a)
					st.hump = from:Lerp(to, a)
					if a * 6 > cracks and cracks < 6 then
						cracks = cracks + 1
						local q = S.ground(M:Lerp(P, a))
						S.part({ size = Vector3.new(0.5, 0.1, 2.2), cf = S.face(q + UP * 0.05, d) * CFrame.Angles(0, (cracks % 2 == 0) and 0.5 or -0.5, 0), color = CRACK, life = 1.6 })
						S.show("props", q + UP, { c = DIRT, n = 2, mode = "cube" })
					end
				end)
			end },
			{ 1.2, function()
				S.anim(0.4, function(a)
					st.shake = 0.5 * a
				end)
				S.show("shake", P, { r = 12, size = 0.3 })
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.shake = 0
				S.show("label", P + UP * 6, { tx = "BUUUOOOM!", c = c, size = 1.4 })
				S.show("ring", P + UP * 0.5, { c = c, r = 6 })
				S.fx("geyser", { c = DIRT, pos = P, r = 4 })
				S.fade(hump, 0.2)
				S.hit(me, P, 4.5, 11 * k, { knock = 10, up = 26, stun = 0.6, fx = item.fx, bag = rec })
			end },
			{ 2.1, function()
				S.pose(me.model, "Head", CFrame.new(), 0.3)
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				S.anim(0.3, function(a)
					st.sink = 3 * (1 - a) - 3 * a
				end)
				S.show("smoke", M + UP * 2, { c = DIRT, n = 5 })
			end },
			{ 2.4, function()
				S.say(me.model, "...MI SENTITE?", cR, 0.7)
				S.fade(horn, 0.3)
				S.fade(bell, 0.3)
			end },
			{ 2.8, function()
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 34,
				pause = 2.9,
				fn = function(me, t)
					return shout(me, t, rec)
				end,
			}
		end,
	}
end
