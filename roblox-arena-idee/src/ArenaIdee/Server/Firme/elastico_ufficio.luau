-- ELASTICHINO (stella M, shoot): gli elastici tirati sulla nuca restano. Al primo colpo e poi ogni cinque,
-- sopra il nemico cala girando una PALLA DI ELASTICI colorati, quella che cresce sulle scrivanie. Gli
-- elastici saltano via uno alla volta e gli schioccano addosso, "TWANG!" (il cerchio e' l'avviso), poi
-- resta il nocciolo, che gli cade in testa e rimbalza via: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORE = Color3.fromRGB(225, 200, 160)
	local BANDS = { Color3.fromRGB(230, 60, 60), Color3.fromRGB(60, 130, 230), Color3.fromRGB(80, 200, 90) }
	local TILT = { CFrame.Angles(0, 0, 0), CFrame.Angles(0, math.pi / 2, 0), CFrame.Angles(0, 0, math.pi / 2) }

	local function ball(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		w.bandBusy = G.now() + 3
		local k = S.mul(item)
		local cC = item.colors[1] or CORE
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(240, 120, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local core = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cC, mat = "Fabric", life = L })
		local bands = {}
		for i = 1, 3 do
			bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.95, 2.95), color = BANDS[i], life = L })
		end
		local st = { y = 22, spin = 0, gone = {} }
		S.loop(function(dt)
			if not core.Parent then
				return false
			end
			st.spin = st.spin + dt * 5
			local cf = CFrame.new(P + UP * st.y) * CFrame.Angles(st.spin * 0.7, st.spin, 0)
			if not st.drop then
				core.CFrame = cf
			end
			for i = 1, 3 do
				if not st.gone[i] then
					bands[i].CFrame = cf * TILT[i]
				end
			end
			return true
		end, L)
		S.anim(0.5, function(a)
			st.y = 22 - 13 * S.ease.out(a)
		end)
		S.say(P + UP * 12, "PALLA DI ELASTICI!", c, 0.8)
		S.warn(P, 3.5, 1.45, c)
		local function twang(i)
			if not (u.alive and bands[i].Parent) then
				return
			end
			st.gone[i] = true
			local b = bands[i]
			S.fly(b, b.Position, P + UP * 1.2, 0.18, 1, function()
				S.fade(b, 0.25)
			end)
			S.show("label", P + UP * (5 + i * 0.7), { tx = "TWANG!", c = BANDS[i], size = 0.9 })
			S.hit(u, P, 3.5, 3 * k, { knock = 6, fx = item.fx, bag = w })
			if i == 3 then
				S.warn(P, 4, 0.75, c)
			end
		end
		S.seq({
			{ 0.6, function()
				twang(1)
			end },
			{ 1.0, function()
				twang(2)
			end },
			{ 1.4, function()
				twang(3)
			end },
			{ 1.95, function()
				st.drop = true
				S.fly(core, core.Position, P + UP * 1.4, 0.2, 0)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOING!", c = cC, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4, 6 * k, { knock = 10, up = 16, stun = 0.3, fx = item.fx, bag = w })
				local away = S.ground(P + d * 10)
				S.fly(core, P + UP * 1.4, away + UP * 1.3, 0.6, 7)
				S.fade(core, 0.7)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.bandBusy or 0) then
				return
			end
			ball(ps, item, w)
		end,
	}
end
