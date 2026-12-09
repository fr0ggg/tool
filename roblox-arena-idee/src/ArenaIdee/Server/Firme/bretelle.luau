-- BRETELLE (stella L, melee): la bretella tirata che fa STAC! resta. Al primo colpo e poi ogni quattro dal
-- cielo scendono due BRETELLE giganti con le mollette d'argento, appese a un bottone che galleggia in alto:
-- "TI TENGO SU!". Le mollette si agganciano alle spalle del nemico, "CLIC! CLIC!", e l'elastico lo tira su
-- come un elastico da salto, "BOING!" due volte (il cerchio e' l'avviso). Poi le mollette mollano: "STAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local SILVER = Color3.fromRGB(200, 205, 215)

	local function strap(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 or not p.Parent then
			return
		end
		p.Size = Vector3.new(0.7, 0.15, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function bungee(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.strapBusy = G.now() + 3.2
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local button = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.4, 2.4), color = cS, mat = "Metal", life = L })
		local s1 = S.part({ size = Vector3.new(0.7, 0.15, 1), color = cR, mat = "Fabric", life = L })
		local s2 = S.part({ size = Vector3.new(0.7, 0.15, 1), color = cR, mat = "Fabric", life = L })
		local k1 = S.part({ size = Vector3.new(1, 0.9, 0.5), color = cS, mat = "Metal", life = L })
		local k2 = S.part({ size = Vector3.new(1, 0.9, 0.5), color = cS, mat = "Metal", life = L })
		local st = { top = 26, drop = 0, hooked = false, gone = false }
		S.loop(function(dt, t)
			if not button.Parent then
				return false
			end
			local T = P + UP * st.top
			button.CFrame = S.face(T, d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.2)
			local body = P + UP * 3
			if st.hooked and e.alive and not st.gone then
				body = G.pos(e) + UP * 1.2
			end
			local a1, a2
			if st.hooked and not st.gone then
				a1 = body + side * 0.9
				a2 = body - side * 0.9
			else
				-- appese al bottone, scendono (drop) o risalgono dopo lo STAC
				a1 = T + side * 1.2 - UP * st.drop
				a2 = T - side * 1.2 - UP * st.drop
			end
			strap(s1, T + side * 0.6, a1)
			strap(s2, T - side * 0.6, a2)
			k1.CFrame = S.face(a1, d)
			k2.CFrame = S.face(a2, d)
			return true
		end, L)
		S.say(P + UP * 9, "TI TENGO SU!", cR, 0.8)
		S.warn(P, 3.5, 0.95, c)
		S.anim(0.5, function(a)
			st.top = 26 - 12 * S.ease.out(a)
			st.drop = 9 * a
		end)
		local function boing(dmg, up, label)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = label, c = cR, size = 1.1 })
			S.hit(u, P, 3.5, dmg * k, { knock = 0, up = up, fx = item.fx, bag = w })
			S.anim(0.3, function(a)
				st.top = 14 + 3 * math.sin(a * math.pi)
			end)
		end
		S.seq({
			{ 0.6, function()
				st.hooked = true
				S.show("label", P + UP * 6, { tx = "CLIC! CLIC!", c = cS, size = 0.9 })
			end },
			{ 0.95, function()
				boing(4, 22, "BOING!")
				S.warn(P, 4, 0.8, c)
			end },
			{ 1.75, function()
				boing(3, 16, "BOING!!")
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				st.gone = true
				st.drop = 4
				S.show("label", P + UP * 9, { tx = "STAC!", c = cR, size = 1.5 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 8 * k, { knock = 30, up = 6, stun = 0.4, fx = item.fx, bag = w })
				S.anim(0.4, function(a)
					st.top = 14 + 16 * a
					st.drop = 4 * (1 - a)
				end)
			end },
			{ 2.75, function()
				S.fade(button, 0.3)
				S.fade(s1, 0.3)
				S.fade(s2, 0.3)
				S.fade(k1, 0.3)
				S.fade(k2, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.strapBusy or 0) then
				return
			end
			bungee(ps, item, w)
		end,
	}
end
