-- COSTUME DA SUPEREROE (stella Q, transform): ti infili la tutina e diventi un eroe come sempre. In piu'
-- fletti le braccia: "MUSCOLI D'ACCIAIO!"... ma sono IMBOTTITURE di gommapiuma! Le quattro imbottiture
-- (spalle e braccia) saltano via dalla tuta, "PLOP!", e piovono sul nemico una alla volta, ognuna nel suo
-- cerchietto: "PUF!". L'ultimo e' il pettorale col tondo dorato, che gli cade addosso di piatto: "SPONF!".
-- Tu resti con la tutina floscia: "...ERANO DI GOMMAPIUMA."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 90, 210)
	local RED = Color3.fromRGB(220, 50, 50)
	local GOLD = Color3.fromRGB(245, 200, 60)
	-- dove stanno le imbottiture sul costume (spalle e braccia)
	local OFFS = { Vector3.new(-1.3, 1.4, 0), Vector3.new(1.3, 1.4, 0), Vector3.new(-1.6, 0.3, 0), Vector3.new(1.6, 0.3, 0) }

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cR = item.colors[2] or RED
		local cG = item.colors[3] or GOLD
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local pads, flying = {}, {}
		for i = 1, 4 do
			pads[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1, 1.2), color = cR, mat = "Fabric", life = 3.6 })
		end
		local chest = S.part({ size = Vector3.new(2.6, 0.5, 2.2), color = cB, mat = "Fabric", life = 3.6 })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = cG, mat = "Metal", life = 3.6 })
		local st = { chestOn = true, puff = 0 }
		-- finche' sono sul costume, le imbottiture seguono il giocatore e si gonfiano
		S.loop(function(dt, t)
			if not (chest.Parent and u.alive and u.root) then
				return false
			end
			local cf = u.root.CFrame
			local s = 1 + st.puff * 0.5 + math.sin(t * 14) * 0.08 * st.puff
			for i = 1, 4 do
				if not flying[i] then
					pads[i].Size = Vector3.new(1.2, 1, 1.2) * s
					pads[i].CFrame = cf * CFrame.new(OFFS[i])
				end
			end
			if st.chestOn then
				chest.CFrame = cf * CFrame.new(0, 0.8, -0.9) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			disc.CFrame = chest.CFrame * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, 3.6)
		S.say(G.pos(u) + UP * 5, "MUSCOLI D'ACCIAIO!", cG, 0.8)
		S.anim(0.5, function(a)
			st.puff = S.ease.back(a)
		end)
		-- le quattro imbottiture: avviso, volo, "PUF!"
		for i = 1, 4 do
			local land = 1.2 + (i - 1) * 0.3
			local ang = (i - 1) * math.pi / 2
			local spot = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.2
			G.after(land - 0.62, function()
				if not (u.alive and pads[i].Parent) then
					return
				end
				S.warn(spot, 3, 0.62, c)
				if i == 1 then
					S.show("label", G.pos(u) + UP * 6, { tx = "PLOP!", c = cR, size = 0.9 })
				end
			end, "costume avviso")
			G.after(land - 0.55, function()
				if not (u.alive and pads[i].Parent) then
					return
				end
				flying[i] = true
				S.fly(pads[i], pads[i].Position, spot + UP * 1.2, 0.55, 7, function()
					if not u.alive then
						return
					end
					S.show("label", spot + UP * 5, { tx = "PUF!", c = cR, size = 0.8 })
					S.fx("poof", { c = cR, pos = spot + UP, r = 1.5 })
					S.hit(u, spot, 3, 3 * k, { knock = 4, fx = item.fx, bag = bag })
					S.fly(pads[i], pads[i].Position, spot + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.5 + UP * 0.6, 0.3, 1.2)
					S.fade(pads[i], 1)
				end, 2)
			end, "costume imbottitura")
		end
		-- il pettorale col tondo dorato
		G.after(2.05, function()
			if not (u.alive and chest.Parent) then
				return
			end
			st.chestOn = false
			S.warn(P, 4, 0.7, c)
			local from = chest.Position
			S.anim(0.7, function(a)
				local p = from:Lerp(P + UP * 2.2, a) + UP * (9 * 4 * a * (1 - a))
				chest.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 9, 0)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6.5, { tx = "SPONF!", c = cG, size = 1.3 })
				S.show("props", P + UP * 2, { c = cR, c2 = cB, n = 8, mode = "ball", size = 0.5 })
				S.hit(u, P, 4, 8 * k, { knock = 8, stun = 0.7, fx = item.fx, bag = bag })
				S.fade(chest, 0.8)
				S.fade(disc, 0.8)
				S.say(G.pos(u) + UP * 5, "...ERANO DI GOMMAPIUMA.", cB, 0.9)
			end)
		end, "costume pettorale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				act(ps, item)
			end, "costume_da_supereroe")
		end,
	}
end
