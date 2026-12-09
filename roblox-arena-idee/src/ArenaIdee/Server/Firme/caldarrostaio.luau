-- CALDARROSTAIO (stella K, shoot): le castagne bollenti a parabola partono come sempre. Al primo colpo e poi
-- ogni quattro, accanto al nemico spunta il BRACIERE con la padella bucata piena di castagne. Il ventaglio di
-- paglia sventola, "FFF! FFF!", la brace si accende e tre castagne saltano fuori sui loro cerchietti: "POP!
-- POP! POP!". Poi dall'alto cala un CARTOCCIO di carta gigante, a testa in giu', proprio su di lui: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(50, 50, 55)
	local NUT = Color3.fromRGB(110, 60, 30)
	local EMBER = Color3.fromRGB(255, 110, 30)
	local PAPER = Color3.fromRGB(225, 205, 160)
	local STRAW = Color3.fromRGB(225, 195, 110)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function roast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cN = item.colors[1] or NUT
		local c = G.fxColor(item.fx, EMBER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local B = S.ground(P + side * 4.5)
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.6, 2.6), cf = CFrame.new(B + UP * 1.5) * VERT, color = IRON, mat = "Metal", life = L })
		local pan = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.2, 3.2), cf = CFrame.new(B + UP * 3.1) * VERT, color = IRON, mat = "Metal", life = L })
		local coal = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.4, 2.4), cf = CFrame.new(B + UP * 2.95) * VERT, color = Color3.fromRGB(90, 30, 20), life = L })
		local fan = S.part({ size = Vector3.new(1.8, 2, 0.15), color = STRAW, mat = "Fabric", life = L })
		local nuts = {}
		for i = 1, 3 do
			local a = i * 2.1
			nuts[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), cf = CFrame.new(B + UP * 3.5 + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.8), color = cN, life = L })
		end
		local st = { wave = 0 }
		S.loop(function(dt, t)
			if not fan.Parent then
				return false
			end
			local q = B + side * 2 + UP * 3
			fan.CFrame = CFrame.lookAt(q, B + UP * 3) * CFrame.Angles(math.sin(t * 22) * 0.6 * st.wave, 0, 0)
			return t < 1.6
		end, 1.6)
		S.say(drum, "CALDARROSTE CALDE!", c, 0.8)
		local spots = { P, P + d * 2.5 - side * 1.5, P - d * 2.5 - side * 1.5 }
		S.seq({
			{ 0.2, function()
				st.wave = 1
				S.say(fan, "FFF! FFF!", STRAW, 0.6)
				for i = 1, 3 do
					S.warn(spots[i], 2.6, 0.75, c)
				end
				S.anim(0.6, function(a)
					coal.Color = Color3.fromRGB(90, 30, 20):Lerp(c, a)
				end)
				coal.Material = Enum.Material.Neon
				S.show("sparkle", B + UP * 3.5, { c = c, n = 10 })
			end },
			{ 0.7, function()
				for i = 1, 3 do
					local n = nuts[i]
					G.after((i - 1) * 0.08, function()
						S.fly(n, n.Position, spots[i] + UP * 0.5, 0.25, 4, function()
							S.fade(n, 0.5)
							if u.alive then
								S.show("label", spots[i] + UP * 4, { tx = "POP!", c = c, size = 0.8 })
								S.hit(u, spots[i], 2.6, 2.5 * k, { knock = 4, burn = 1, fx = item.fx, bag = w })
							end
						end, 2)
					end, "caldarrostaio pop")
				end
			end },
			{ 1.3, function()
				P = S.ground(G.pos(e))
				S.warn(P, 4, 0.75, c)
				S.show("label", P + UP * 9, { tx = "CARTOCCIO!", c = PAPER, size = 1 })
				-- il cartoccio a testa in giu': tre anelli di carta, largo in basso e stretto in alto
				local cone = {}
				for i = 1, 3 do
					local r = 8.5 - i * 2
					cone[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.2, r, r), color = item.colors[2] or PAPER, mat = "Fabric", life = 1.6 })
				end
				S.anim(0.75, function(a)
					local y = 16 - 15 * a * a
					for i = 1, 3 do
						cone[i].CFrame = CFrame.new(P + UP * (y + (i - 1) * 2)) * VERT
					end
				end, function()
					for i = 1, 3 do
						S.fade(cone[i], 0.6)
					end
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TOC!", c = c, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "ball", c = cN, c2 = c, n = 10, size = 0.5 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4, 7 * k, { knock = 12, stun = 0.6, burn = 2, fx = item.fx, bag = w })
			end },
			{ 2.5, function()
				S.fade(drum, 0.4)
				S.fade(pan, 0.4)
				S.fade(coal, 0.4)
				S.fade(fan, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			roast(ps, item, w)
		end,
	}
end
