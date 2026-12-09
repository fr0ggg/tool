-- TIRARE (stella R, force): lo strattone che ti porta addosso chi hai davanti resta. Al primo colpo e poi
-- ogni tre, sotto il nemico si stende una lunga TOVAGLIA a righe con sopra piatto, bicchiere e vaso di fiori,
-- e dalla tua parte spunta da terra una manona che ne afferra il bordo: "IL TRUCCO DELLA TOVAGLIA...". Il
-- cerchio avvisa, "UNO... DUE...", e "TRE!": la mano da' uno strattone fortissimo, la tovaglia sfila via verso
-- di te e il nemico perde l'equilibrio e ti vola incontro, stordito. Piatto, bicchiere e fiori invece restano
-- li', fermi al loro posto: "TA-DAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(250, 250, 245)
	local STRIPE = Color3.fromRGB(215, 55, 55)
	local GLOVE = Color3.fromRGB(235, 210, 170)
	local CL = 10

	local function trick(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.tiT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STRIPE
		local cH = item.colors[2] or GLOVE
		local c = G.fxColor(item.fx, STRIPE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local cloth = S.part({ size = Vector3.new(4.5, 0.08, CL), color = CLOTH, mat = "Fabric", life = L })
		local stripes = {}
		for i = 1, 4 do
			stripes[i] = S.part({ size = Vector3.new(0.5, 0.1, CL), color = cS, mat = "Fabric", life = L })
		end
		local palm = S.part({ size = Vector3.new(1.8, 0.6, 1.8), color = cH, life = L })
		local fingers = {}
		for i = 1, 4 do
			fingers[i] = S.part({ size = Vector3.new(0.38, 0.38, 1.2), color = cH, life = L })
		end
		local thumb = S.part({ size = Vector3.new(0.4, 0.4, 1), color = cH, life = L })
		-- i piatti: fermi dove sono, la tovaglia scorre via da sotto
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = CLOTH, cf = CFrame.new(P + side * 1.7 + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = Color3.fromRGB(190, 230, 255), transp = 0.4, mat = "Glass", cf = CFrame.new(P - side * 1.7 + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local vase = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.7, 0.7), color = Color3.fromRGB(80, 120, 220), cf = CFrame.new(P + d * 2.2 + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local flower = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(255, 200, 60), cf = CFrame.new(P + d * 2.2 + UP * 1.5), life = L })
		-- off: quanto la tovaglia e' sfilata verso di te; hy: salita della mano; curl: dita chiuse
		local st = { off = 0, hy = -3, curl = 0 }
		S.loop(function(dt, t)
			if not cloth.Parent then
				return false
			end
			local C = P + d * 2.5 - d * (CL / 2) - d * st.off + UP * 0.05
			local cf = CFrame.lookAt(C, C + d)
			cloth.CFrame = cf
			for i = 1, 4 do
				stripes[i].CFrame = cf * CFrame.new(-1.65 + (i - 1) * 1.1, 0.02, 0)
			end
			local H = C - d * (CL / 2 + 0.7) + UP * (0.4 + st.hy)
			local pc = CFrame.lookAt(H, H + d)
			palm.CFrame = pc
			for i = 1, 4 do
				fingers[i].CFrame = pc * CFrame.new(-0.66 + (i - 1) * 0.44, 0, -0.9) * CFrame.Angles(-st.curl, 0, 0) * CFrame.new(0, 0, -0.55)
			end
			thumb.CFrame = pc * CFrame.new(1.05, 0.1, -0.3) * CFrame.Angles(0, -0.6 + st.curl * 0.4, 0) * CFrame.new(0, 0, -0.45)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.hy = -3 * (1 - S.ease.out(a))
		end)
		S.say(palm, "IL TRUCCO DELLA TOVAGLIA...", cH, 0.8)
		S.seq({
			{ 0.35, function()
				S.anim(0.2, function(a)
					st.curl = 1.4 * a
				end)
				S.warn(P, 3.5, 1, c)
				S.say(P + UP * 6, "UNO...", cS, 0.45)
			end },
			{ 0.85, function()
				S.say(P + UP * 6, "DUE...", cS, 0.45)
				S.anim(0.3, function(a)
					st.off = -0.3 * a
				end)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TRE!", c = c, size = 1.3 })
				S.anim(0.18, function(a)
					st.off = -0.3 + (CL + 1.5) * a
				end)
				-- il colpo parte da dietro di lui: la spinta lo porta verso di te
				S.hit(u, P + d * 3, 4.5, 7 * k, { knock = 38, up = 12, stun = 1, fx = item.fx, bag = bag })
				S.show("smoke", P + UP, { c = CLOTH, n = 5 })
			end },
			{ 1.65, function()
				S.show("label", P + d * 2 + UP * 4, { tx = "TA-DAAA!", c = cS, size = 1.2 })
				S.show("sparkle", P + UP * 1.5, { c = Color3.fromRGB(255, 230, 120), n = 8 })
				S.fade(cloth, 0.5)
				for i = 1, 4 do
					S.fade(stripes[i], 0.5)
				end
				S.anim(0.4, function(a)
					st.hy = -3 * a
				end)
			end },
			{ 2.3, function()
				S.fade(plate, 0.4)
				S.fade(glass, 0.4)
				S.fade(vase, 0.4)
				S.fade(flower, 0.4)
				S.fade(palm, 0.3)
				S.fade(thumb, 0.3)
				for i = 1, 4 do
					S.fade(fingers[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.tiT or 0) then
				return
			end
			trick(ps, item, w)
		end,
	}
end
