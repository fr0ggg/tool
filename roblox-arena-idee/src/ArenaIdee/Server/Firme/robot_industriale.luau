-- ROBOT INDUSTRIALE (stella T, build): il braccio arancione che inchioda chi si avvicina resta. In piu' accanto
-- al nemico si pianta un secondo braccio da fabbrica con la sua RASTRELLIERA DEGLI UTENSILI. "CAMBIO
-- UTENSILE!": aggancia una PIUMA gigante e gli fa il solletico a velocita' di catena di montaggio,
-- "ZIP-ZIP-ZIP!", e il nemico ridacchia tutto confuso (il cerchio e' l'avviso). "CAMBIO UTENSILE!": rimette la
-- piuma al suo posto, CLIC, aggancia una PALETTA di gommapiuma, la carica all'indietro e "SPLOFF!", lo
-- spedisce in aria. Poi torna dritto in posa, preciso al millimetro: "CICLO COMPLETATO.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(250, 120, 30)
	local DARK = Color3.fromRGB(55, 55, 65)
	local FEATHER = Color3.fromRGB(250, 170, 210)
	local FOAM = Color3.fromRGB(90, 200, 240)

	local function seg(p, a, b, w)
		local l = math.max(0.2, (b - a).Magnitude)
		p.Size = Vector3.new(w, w, l)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cO = item.colors[1] or ORANGE
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cO)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P - d * 3.5 + side * 3.5)
		local RK = S.ground(B - d * 2.5 + side * 2)
		local L = 3.8
		local base = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.6, 2.6), color = cD, mat = "Metal", life = L, cf = CFrame.new(B + UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2) })
		local up1 = S.part({ size = Vector3.new(1, 1, 1), color = cO, mat = "Metal", life = L })
		local up2 = S.part({ size = Vector3.new(1, 1, 1), color = cO, mat = "Metal", life = L })
		local joint = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cD, mat = "Metal", life = L })
		local rack = S.part({ size = Vector3.new(0.4, 3.2, 3), color = cD, mat = "DiamondPlate", life = L, cf = S.face(RK + UP * 1.6, side) })
		local feather = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.9, 3.2), color = FEATHER, mat = "Fabric", life = L })
		local paddle = S.part({ size = Vector3.new(2.4, 0.5, 2.8), color = FOAM, mat = "Foil", life = L })
		local slotF = RK + UP * 2.6 - d * 0.7
		local slotP = RK + UP * 1.2 + d * 0.7
		local SH = B + UP * 2.6
		-- tip = punta del braccio, tool = utensile in mano ("feather"/"paddle"/nil), wig = solletico
		local st = { tip = SH + UP * 3, tool = nil, wig = 0, swing = 0 }
		S.loop(function(dt, t)
			if not base.Parent or st.dead then
				return false
			end
			local tip = st.tip + side * math.sin(t * 40) * 0.6 * st.wig
			local flat = Vector3.new(tip.X - SH.X, 0, tip.Z - SH.Z)
			local elbow = (SH + tip) / 2 + UP * 2.2 - (flat.Magnitude > 0.1 and flat.Unit or d) * 0.6
			seg(up1, SH, elbow, 1)
			seg(up2, elbow, tip, 0.8)
			joint.CFrame = CFrame.new(elbow)
			local dirT = (tip - elbow).Magnitude > 0.1 and (tip - elbow).Unit or d
			local hold = CFrame.lookAt(tip, tip + dirT)
			if st.tool == "feather" then
				feather.CFrame = hold * CFrame.Angles(0, 0, st.wig * math.sin(t * 50) * 0.5) * CFrame.new(0, 0, -1.4)
			else
				feather.CFrame = S.face(slotF, d) * CFrame.Angles(math.rad(-60), 0, 0)
			end
			if st.tool == "paddle" then
				paddle.CFrame = hold * CFrame.Angles(st.swing, 0, 0) * CFrame.new(0, 0, -1.6)
			else
				paddle.CFrame = S.face(slotP, side) * CFrame.Angles(math.rad(80), 0, 0)
			end
			return S.alive(rec)
		end, L)
		-- la mira si blocca quando compare il cerchio (il nemico puo' essersi spostato)
		local function relock()
			local e2 = S.enemy(u, 30)
			if e2 and (G.pos(e2) - P).Magnitude < 14 then
				P = S.ground(G.pos(e2))
			end
		end
		local function move(to, time, done)
			local from = st.tip
			S.anim(time, function(a)
				st.tip = from:Lerp(to, S.ease.inOut(a))
			end, done)
		end
		S.fx("spawn", { c = cO, pos = B, r = 2.5 })
		S.seq({
			{ 0.15, function()
				S.say(base, "CAMBIO UTENSILE!", cO, 0.5)
				move(slotF + side * 0.6, 0.3, function()
					st.tool = "feather"
					S.show("label", slotF + UP * 1.5, { tx = "CLIC!", c = cD, size = 0.6 })
				end)
			end },
			{ 0.55, function()
				relock()
				S.warn(P, 3, 0.95, c)
				move(P + UP * 3 - d * 1.2, 0.3)
			end },
			{ 0.9, function()
				st.wig = 1
				S.show("label", P + UP * 5, { tx = "ZIP-ZIP-ZIP!", c = FEATHER, size = 0.9 })
			end },
			{ 1.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(P + UP * 6, "HIHIHI!", FEATHER, 0.6)
				local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.4, 1, u)
				end
			end },
			{ 1.6, function()
				st.wig = 0
				S.say(base, "CAMBIO UTENSILE!", cO, 0.5)
				move(slotF + side * 0.6, 0.22, function()
					st.tool = nil
					S.show("label", slotF + UP * 1.5, { tx = "CLIC!", c = cD, size = 0.6 })
					move(slotP + side * 0.6, 0.18, function()
						st.tool = "paddle"
					end)
				end)
			end },
			{ 2.05, function()
				relock()
				S.warn(P, 3.6, 0.75, c)
				move(SH + UP * 3.5 - d * 1.5 - side * 0.5, 0.35)
				S.anim(0.35, function(a)
					st.swing = -0.8 * a
				end)
			end },
			{ 2.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				move(P + UP * 1.5 + d * 0.5, 0.1)
				S.anim(0.1, function(a)
					st.swing = -0.8 + 1.6 * a
				end)
			end },
			{ 2.8, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOFF!", c = FOAM, size = 1.4 })
				S.fx("pop", { c = FOAM, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3.6, 9 * k, { knock = 24, up = 30, fx = item.fx, bag = rec })
			end },
			{ 2.95, function()
				st.swing = 0
				move(SH + UP * 3, 0.3, function()
					S.say(base, "CICLO COMPLETATO.", cO, 0.6)
				end)
			end },
			{ 3.5, function()
				st.dead = true
				S.fade(base, 0.2)
				S.fade(up1, 0.2)
				S.fade(up2, 0.2)
				S.fade(joint, 0.2)
				S.fade(rack, 0.2)
				S.fade(feather, 0.2)
				S.fade(paddle, 0.2)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "robot_industriale")
		end,
	}
end
