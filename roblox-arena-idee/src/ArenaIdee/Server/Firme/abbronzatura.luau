-- ABBRONZATURA (stella K, buff): ti stendi al sole e ti ricarichi come sempre. In piu' ti arrivano in faccia
-- due occhialoni da sole e accanto a te si apre un pannello riflettente argentato: "UN PO' DI SOLE...". Il
-- pannello raccoglie il raggio dal cielo e lo rimanda sul nemico (cerchio d'avviso): "SFRIGOLA!", tre vampate
-- e poi "ABBRONZATO!". Alla fine togli gli occhiali... e ti resta il segno chiaro a forma di occhiali: "OPS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 210, 60)
	local HOT = Color3.fromRGB(255, 130, 40)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local DARK = Color3.fromRGB(25, 25, 30)
	local PALE = Color3.fromRGB(255, 245, 225)

	local function tan(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local c = G.fxColor(item.fx, item.colors[2] or HOT)
		local head = u.model and u.model:FindFirstChild("Head")
		local function faceCF()
			if head and head.Parent then
				return head.CFrame
			end
			return u.root.CFrame * CFrame.new(0, 1.6, 0)
		end
		-- gli occhialoni (seguono la testa)
		local lensL = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.7, 0.7), color = DARK, neon = false, life = 3.4 })
		local lensR = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.7, 0.7), color = DARK, life = 3.4 })
		local bridge = S.part({ size = Vector3.new(0.35, 0.1, 0.1), color = cS, life = 3.4 })
		local g = { on = true }
		S.loop(function()
			if not (lensL.Parent and g.on and u.alive) then
				return false
			end
			local cf = faceCF() * CFrame.new(0, 0.15, -0.62)
			lensL.CFrame = cf * CFrame.new(-0.36, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			lensR.CFrame = cf * CFrame.new(0.36, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			bridge.CFrame = cf
			return true
		end, 3.4)
		S.say(u.model, "UN PO' DI SOLE...", cS, 0.8)
		S.show("spot", u.model, { c = cS, dur = 2.2 })
		local e = S.enemy(u, 60)
		local O = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il pannello riflettente: centro e due ante che si aprono
		local M = O + side * 3 + d * 1.5 + UP * 3
		local mid = S.part({ size = Vector3.new(2.4, 3.4, 0.12), color = SILVER, mat = "Foil", life = 3 })
		local flapL = S.part({ size = Vector3.new(2, 3.4, 0.12), color = SILVER, mat = "Foil", life = 3 })
		local flapR = S.part({ size = Vector3.new(2, 3.4, 0.12), color = SILVER, mat = "Foil", life = 3 })
		local pan = { open = 0 }
		local look = (G.flatDir(M, P) + UP * 0.8).Unit
		S.loop(function()
			if not mid.Parent then
				return false
			end
			local cf = CFrame.lookAt(M, M + look)
			local ang = (1 - pan.open) * 1.5
			mid.CFrame = cf
			flapL.CFrame = cf * CFrame.new(-1.2, 0, 0) * CFrame.Angles(0, -ang - 0.25, 0) * CFrame.new(-1, 0, 0)
			flapR.CFrame = cf * CFrame.new(1.2, 0, 0) * CFrame.Angles(0, ang + 0.25, 0) * CFrame.new(1, 0, 0)
			return true
		end, 3)
		S.anim(0.4, function(a)
			pan.open = S.ease.back(a)
		end)
		S.warn(P, 3.6, 1.0, c)
		S.seq({
			{ 0.4, function()
				S.fx("line", { c = cS, from = M + UP * 40 + side * 10, to = M, w = 0.6 })
				S.say(mid, "RIFLETTO!", SILVER, 0.6)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				for i = 0, 2 do
					G.after(i * 0.3, function()
						if not u.alive then
							return
						end
						S.fx("line", { c = cS, from = M, to = P + UP * 2, w = 0.5 + i * 0.25 })
						S.show("label", P + UP * 6, { tx = "SFRIGOLA!", c = c, size = 0.7 + i * 0.1 })
						S.hit(u, P, 3.6, 2.5 * k, { knock = 0, burn = 1, fx = item.fx, bag = bag })
					end, "abbronzatura vampata")
				end
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.fx("line", { big = true, c = cS, from = M, to = P + UP * 2, w = 1.4 })
				S.fx("blast", { c = c, pos = P, r = 3.6 })
				S.show("label", P + UP * 7, { tx = "ABBRONZATO!", c = HOT, size = 1.3 })
				S.hit(u, P, 3.6, 6 * k, { knock = 18, up = 6, burn = 1.5, fx = item.fx, bag = bag })
				pan.open = 1
				S.fade(mid, 0.4)
				S.fade(flapL, 0.4)
				S.fade(flapR, 0.4)
			end },
			-- via gli occhiali: resta il segno chiaro
			{ 2.4, function()
				if not (u.alive and lensL.Parent) then
					return
				end
				g.on = false
				local cf = faceCF() * CFrame.new(0, 0.15, -0.6)
				S.fly(lensL, lensL.Position, lensL.Position + UP * 4 + side * 2, 0.5, 2, function() S.fade(lensL, 0.2) end)
				S.fly(lensR, lensR.Position, lensR.Position + UP * 4 + side * 2.6, 0.5, 2, function() S.fade(lensR, 0.2) end)
				S.fade(bridge, 0.3)
				local m1 = S.part({ shape = "Cylinder", size = Vector3.new(0.05, 0.62, 0.62), color = PALE, life = 2.2 })
				local m2 = S.part({ shape = "Cylinder", size = Vector3.new(0.05, 0.62, 0.62), color = PALE, life = 2.2 })
				S.loop(function(dt, t)
					if not (m1.Parent and u.alive) then
						return false
					end
					cf = faceCF() * CFrame.new(0, 0.15, -0.6)
					m1.CFrame = cf * CFrame.new(-0.36, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
					m2.CFrame = cf * CFrame.new(0.36, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
					return t < 2
				end, 2.2)
				S.say(u.model, "OPS! IL SEGNO DEGLI OCCHIALI!", cS, 1.2)
				S.show("confetti", u.model, { c = cS, c2 = HOT, n = 12 })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			tan(ps, item)
		end,
	}
end
