-- FORTINO DI CUSCINI (stella M, shield): ti chiudi nel fortino di cuscini come sempre. In piu' i cuscini
-- avanzati si impilano da soli in un GUARDIANO DEL FORTINO: due cuscinetti per gambe, un cuscinone per
-- pancia e uno con i bottoni per testa. Trotterella dal nemico ("ALT! CHI VA LA'?"), gonfia la pancia e
-- "PANCIATA!" lo spinge via. Poi perde l'equilibrio e gli crolla addosso tutto morbido: "CROLLO MORBIDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BTN = Color3.fromRGB(40, 40, 60)

	local function guard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(200, 170, 240)
		local c2 = item.colors[2] or Color3.fromRGB(255, 180, 210)
		local c = G.fxColor(item.fx, c1)
		local L = 3.8
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local T = P - d * 4
		local st = { pos = O + d * 3, belly = 0, tip = 0, walk = 0, build = 0 }
		local legL = S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = c2, mat = "Fabric", life = L })
		local legR = S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = c2, mat = "Fabric", life = L })
		local body = S.part({ size = Vector3.new(3.4, 3, 2.2), color = c1, mat = "Fabric", life = L })
		local head = S.part({ size = Vector3.new(2.4, 1.8, 1.6), color = c2, mat = "Fabric", life = L })
		local eL = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = BTN, life = L })
		local eR = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = BTN, life = L })
		S.loop(function()
			if not body.Parent then
				return false
			end
			local b = st.build
			local base = S.face(st.pos, d) * CFrame.Angles(-st.tip * 1.45, 0, 0)
			local sw = math.sin(st.walk * 12) * 0.5
			legL.CFrame = base * CFrame.new(-0.8, 0.7 + math.max(0, sw), 0)
			legR.CFrame = base * CFrame.new(0.8, 0.7 + math.max(0, -sw), 0)
			body.Size = Vector3.new(3.4 + st.belly, 3, 2.2 + st.belly * 1.5)
			body.CFrame = base * CFrame.new(0, 1.4 + 1.5 * b, -st.belly * 0.7)
			head.CFrame = base * CFrame.new(0, 2.9 + 2.9 * b, 0) * CFrame.Angles(0, 0, sw * 0.15)
			eL.CFrame = head.CFrame * CFrame.new(-0.5, 0.15, -0.82) * CFrame.Angles(0, math.pi / 2, 0)
			eR.CFrame = head.CFrame * CFrame.new(0.5, 0.15, -0.82) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.build = S.ease.back(a)
		end)
		S.seq({
			{ 0.35, function()
				S.say(head, "ALT! CHI VA LA'?", c1, 0.8)
				local from = st.pos
				S.anim(0.75, function(a)
					st.pos = from:Lerp(T, a)
					st.walk = a
				end)
			end },
			{ 1.0, function()
				S.warn(P, 4, 0.7, c)
				S.anim(0.6, function(a)
					st.belly = a * 1.2
				end)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				st.belly = 2.4
				S.show("label", P + UP * 6, { tx = "PANCIATA!", c = c2, size = 1.3 })
				S.hit(u, P, 4, 7 * k, { knock = 26, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.belly = 2.4 * (1 - a)
				end)
			end },
			{ 2.05, function()
				S.say(head, "OH OH...", c1, 0.6)
				local Q = S.ground(T + d * 5)
				S.warn(Q, 4.5, 0.7, c)
				S.anim(0.7, function(a)
					st.tip = a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 5, { tx = "CROLLO MORBIDO!", c = c, size = 1.2 })
					S.show("props", Q + UP * 2, { c = c2, n = 8, mode = "cube" })
					S.show("glyphs", Q + UP * 3, { tx = "~", c = Color3.new(1, 1, 1), n = 6 })
					S.hit(u, Q, 4.5, 6 * k, { knock = 8, slow = 1.5, stun = 0.5, fx = item.fx, bag = bag })
				end)
			end },
			{ 3.2, function()
				for _, p in ipairs({ legL, legR, body, head, eL, eR }) do
					S.fade(p, 0.4)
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
			G.after(0.2, function()
				guard(ps, item)
			end, "fortino cuscini")
		end,
	}
end
