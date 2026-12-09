-- PINZA RACCOGLI RIFIUTI (stella N, melee): le pinzate normali restano. Al primo colpo e poi
-- ogni quattro dal cielo scende una PINZA GIGANTE col manico verde: si apre sopra il nemico (cerchio =
-- avviso) e "CARTACCIA TROVATA!" lo pizzica e lo tira su. Lo scuote tre volte e dalle tasche cadono
-- foglie secche, tappi di bottiglia e palline di carta: "TIC TAC TOC!". Poi sotto di lui si spalanca un sacco della spazzatura: "NEL SACCO!", la pinza
-- lo lascia cadere dentro, il sacco fa il nodo e rimbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BAG = Color3.fromRGB(35, 40, 45)
	local LEAF = Color3.fromRGB(190, 130, 50)
	local PAPER = Color3.fromRGB(240, 240, 230)
	local CAP = Color3.fromRGB(220, 60, 50)

	local function claw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or Color3.fromRGB(150, 155, 160)
		local cV = item.colors[2] or Color3.fromRGB(60, 170, 70)
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(14, 0.6, 0.6), color = cG, mat = "Metal", life = L })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(2.5, 1, 1), color = cV, life = L })
		local jawA = S.part({ size = Vector3.new(0.5, 3, 1.4), color = cV, life = L })
		local jawB = S.part({ size = Vector3.new(0.5, 3, 1.4), color = cV, life = L })
		local bag = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = BAG, transp = 1, life = L })
		local knot = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = BAG, transp = 1, life = L })
		local st = { y = 22, open = 1, sway = 0, bag = 0, hop = 0 }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local tip = P + UP * st.y + Vector3.new(math.sin(t * 25) * st.sway, 0, 0)
			pole.CFrame = CFrame.new(tip + UP * 8.5) * CFrame.Angles(0, 0, math.pi / 2)
			grip.CFrame = CFrame.new(tip + UP * 14.5) * CFrame.Angles(0, 0, math.pi / 2)
			local o = 0.15 + 0.5 * st.open
			jawA.CFrame = CFrame.new(tip + UP * 1.4) * CFrame.Angles(0, 0, o) * CFrame.new(0, -1.5, 0)
			jawB.CFrame = CFrame.new(tip + UP * 1.4) * CFrame.Angles(0, 0, -o) * CFrame.new(0, -1.5, 0)
			local b = math.max(0.2, st.bag)
			bag.Size = Vector3.new(b, b * 0.8, b)
			bag.CFrame = CFrame.new(P + UP * (b * 0.4 + st.hop))
			knot.CFrame = CFrame.new(P + UP * (b * 0.8 + 0.3 + st.hop))
			return true
		end, L)
		S.say(u.model, "OCCHIO ALLE CARTACCE!", cV, 0.8)
		S.warn(P, 3.5, 0.8, c)
		S.anim(0.7, function(a)
			st.y = 22 - 18 * S.ease.out(a)
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				st.open = 0
				S.show("label", P + UP * 7, { tx = "CARTACCIA TROVATA!", c = cV, size = 1 })
				local n = S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = w })
				if n > 0 then
					S.status(e, "lift", 1.2, 1, u)
				end
				S.anim(0.4, function(a)
					st.y = 4 + 5 * a
				end)
			end },
			{ 1.2, function()
				st.sway = 0.8
				S.say(P + UP * 12, "SCUOTI SCUOTI!", cG, 0.8)
				for i = 0, 2 do
					G.after(i * 0.25, function()
						S.show("props", P + UP * 6, { mode = (i == 1) and "wedge" or ((i == 2) and "cyl" or "ball"), c = (i == 1) and LEAF or ((i == 2) and CAP or PAPER), c2 = PAPER, n = 5, size = 0.4 })
					end, "pinza tasche")
				end
				S.show("label", P + UP * 11, { tx = "TIC TAC TOC!", c = PAPER, size = 0.9 })
				S.warn(P, 3, 0.8, BAG)
				bag.Transparency = 0
				S.anim(0.3, function(a)
					st.bag = 4 * S.ease.back(a)
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				st.sway = 0
				st.open = 1
				S.show("label", P + UP * 6, { tx = "NEL SACCO!", c = cV, size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 7 * k, { knock = 6, up = 12, stun = 0.4, fx = item.fx, bag = w })
				knot.Transparency = 0
				S.anim(0.25, function(a)
					st.bag = 4 - 1.2 * a
				end)
				S.anim(0.6, function(a)
					st.y = 9 + 14 * a
				end)
			end },
			{ 2.5, function()
				S.say(bag, "NODO!", BAG, 0.5)
				S.anim(0.6, function(a)
					st.hop = math.abs(math.sin(a * math.pi * 2)) * 3 * (1 - a)
				end)
				S.fade(bag, 0.8)
				S.fade(knot, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			claw(ps, item, w)
		end,
	}
end
