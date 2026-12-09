-- LEGNAIA (stella S, build): la catasta di legna che ti fa da muro resta. In piu' i ciocchi saltano fuori
-- uno alla volta e volano attorno al nemico, incrociandosi agli angoli come in una vera BAITA: "TOC! TOC!"
-- (il cerchio e' l'avviso). Sopra cade il tetto: "BAITA FINITA!". Da dentro si sente "TOC TOC... C'E'
-- NESSUNO?", poi le pareti si stringono, "STRETTA!", e il tetto si alza come un coperchio: "SFRATTATO!",
-- il nemico schizza fuori dal comignolo in alto e la baita si smonta rotolando via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(120, 80, 45)
	local WOOD = Color3.fromRGB(205, 160, 105)
	local ROOF = Color3.fromRGB(150, 60, 45)
	local H = 2.7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[2] or BARK
				local cW = item.colors[1] or WOOD
				local c = G.fxColor(item.fx, cW)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local O = G.pos(u) + UP * 3
				local L = 3.6
				-- squeeze: pareti che si stringono, lid: tetto che si alza, roll: smontaggio
				local st = { squeeze = 0, lid = 0, roofY = 12, roll = 0 }
				local logs = {}
				for i = 1, 8 do
					local layer = math.floor((i - 1) / 2)
					local alongD = (layer % 2 == 0)
					local sg = (i % 2 == 0) and 1 or -1
					local lg = { layer = layer, alongD = alongD, sg = sg, a = 0, from = O }
					lg.p = S.part({ shape = "Cylinder", size = Vector3.new(6.4, 1.1, 1.1), color = (i % 2 == 0) and cB or cW, mat = "Wood", life = L, cf = CFrame.new(O - UP * 30) })
					logs[i] = lg
				end
				local roofA = S.part({ size = Vector3.new(6.8, 0.35, 3.9), color = ROOF, mat = "WoodPlanks", life = L })
				local roofB = S.part({ size = Vector3.new(6.8, 0.35, 3.9), color = ROOF, mat = "WoodPlanks", life = L })
				local function slot(lg)
					local off = H - st.squeeze * 0.9
					local y = 0.55 + lg.layer * 1.05
					local axis = lg.alongD and d or side
					local across = lg.alongD and side or d
					local pos = P + across * (lg.sg * off) + UP * y + across * (lg.sg * st.roll * 8)
					return CFrame.lookAt(pos, pos + across) * CFrame.Angles(0, math.pi / 2, 0), axis
				end
				S.loop(function(dt, t)
					if not roofA.Parent then
						return false
					end
					for i = 1, 8 do
						local lg = logs[i]
						if lg.a > 0 then
							local cf = slot(lg)
							local p = lg.from:Lerp(cf.Position, lg.a) + UP * math.sin(lg.a * math.pi) * 5
							cf = cf - cf.Position + p
							lg.p.CFrame = cf * CFrame.Angles(st.roll * t * 6 * lg.sg, 0, 0)
						end
					end
					local top = P + UP * (4.6 + st.roofY)
					local pivot = CFrame.lookAt(top, top + side) * CFrame.Angles(-st.lid * 1.2, 0, 0)
					roofA.CFrame = pivot * CFrame.Angles(0.55, 0, 0) * CFrame.new(0, 0, 1.75)
					roofB.CFrame = pivot * CFrame.Angles(-0.55, 0, 0) * CFrame.new(0, 0, -1.75)
					return S.alive(rec)
				end, L)
				S.warn(P, 3.8, 2.1, c)
				for i = 1, 8 do
					G.after(0.1 + (i - 1) * 0.16, function()
						local lg = logs[i]
						S.anim(0.35, function(a)
							lg.a = a
						end, function()
							if i % 2 == 0 then
								S.say(lg.p, (i % 4 == 0) and "TOC!" or "TAC!", cW, 0.25)
							end
						end)
					end, "legnaia ciocco")
				end
				S.seq({
					{ 1.55, function()
						S.anim(0.3, function(a)
							st.roofY = 12 * (1 - a * a)
						end, function()
							S.say(roofA, "BAITA FINITA!", cW, 0.6)
							S.fx("thud", { pos = P, r = 4 })
						end)
					end },
					{ 1.95, function()
						S.say(P + UP * 3, "TOC TOC... C'E' NESSUNO?", cB, 0.6)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.squeeze = a
						end)
						S.show("label", P + UP * 6, { tx = "STRETTA!", c = cW, size = 1 })
						S.hit(u, P, 3.8, 7 * k, { knock = 2, fx = item.fx, bag = rec })
						S.warn(P, 3, 0.6, c)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.lid = S.ease.out(a)
						end)
						S.show("label", P + UP * 8, { tx = "SFRATTATO!", c = ROOF, size = 1.3 })
						S.fx("blast", { c = cW, pos = P + UP * 3, r = 3 })
						S.hit(u, P, 3, 7 * k, { knock = 4, up = 30, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.anim(0.4, function(a)
							st.squeeze = 1 - a
							st.roll = a
						end)
						for i = 1, 8 do
							S.fade(logs[i].p, 0.4)
						end
						S.fade(roofA, 0.4)
						S.fade(roofB, 0.4)
					end },
				})
			end, "legnaia")
		end,
	}
end
