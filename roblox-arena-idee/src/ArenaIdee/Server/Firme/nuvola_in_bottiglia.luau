-- NUVOLA IN BOTTIGLIA (stella O, strike): la nuvoletta che piove solo sui nemici resta. In piu' accanto al
-- nemico appare una grossa bottiglia col tappo, attaccata a una pompa da bici: "POMPA! POMPA! POMPA!", la
-- bottiglia si gonfia e trema (il cerchio e' l'avviso). "POP!": il tappo schizza in alto e gli ricade in
-- testa, "TAPPO!", mentre dal collo esce una nuvoletta bianca che gli si piazza sopra e piove: "PIOVE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 240)
	local CORK = Color3.fromRGB(180, 130, 80)
	local PUMP = Color3.fromRGB(230, 60, 60)
	local CLOUD = Color3.fromRGB(245, 245, 250)

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[2] or GLASS
			local c = G.fxColor(item.fx, Color3.fromRGB(90, 170, 255))
			local L = 4.1
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or spot)
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = dir
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local B = P + side * 5 + UP * 3
			local body = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 3, 3), color = cG, mat = "Glass", transp = 0.45, life = L })
			local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = cG, mat = "Glass", transp = 0.45, life = L })
			local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1, 1), color = CORK, mat = "Wood", life = L })
			local barrel = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.9, 0.9), color = PUMP, life = L })
			local rod = S.part({ size = Vector3.new(0.25, 2, 0.25), color = Color3.fromRGB(60, 60, 60), life = L })
			local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.45, 0.45), color = Color3.fromRGB(40, 40, 40), life = L })
			local hose = S.part({ size = Vector3.new(1, 0.2, 0.2), color = Color3.fromRGB(40, 40, 40), life = L })
			local puffs = {}
			local st = { pump = 0, swell = 1, shake = 0, corked = true, cloud = nil, cs = 0 }
			local Q = B + side * 3.2 - UP * 1.3
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local jig = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * 0.12 * st.shake
				local bc = CFrame.new(B + jig)
				body.Size = Vector3.new(4.5, 3 * st.swell, 3 * st.swell)
				body.CFrame = bc * CFrame.Angles(0, 0, math.pi / 2)
				neck.CFrame = bc * CFrame.new(0, 2.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
				if st.corked then
					cork.CFrame = bc * CFrame.new(0, 3.8, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				barrel.CFrame = CFrame.new(Q) * CFrame.Angles(0, 0, math.pi / 2)
				local rt = Q + UP * (1.7 + 1.6 * st.pump)
				rod.CFrame = CFrame.new(rt - UP * 0.9)
				grip.CFrame = CFrame.lookAt(rt, rt + d)
				bar(hose, Q - UP * 1.5, B - UP * 2.2 + jig, 0.2)
				if st.cloud then
					for i = 1, #puffs do
						local a = i * 2 * math.pi / #puffs + t * 0.6
						puffs[i].CFrame = CFrame.new(st.cloud + Vector3.new(math.cos(a) * 1.6 * st.cs, math.sin(t * 3 + i) * 0.2, math.sin(a) * 1.6 * st.cs))
						puffs[i].Size = Vector3.new(2.6, 2.2, 2.6) * st.cs
					end
				end
				return S.alive(rec)
			end, L)
			S.warn(P, 3.5, 1.4, c)
			for i = 1, 3 do
				G.after(0.15 + (i - 1) * 0.35, function()
					S.anim(0.3, function(a)
						st.pump = math.cos(a * math.pi * 2) * 0.5 + 0.5
					end)
					st.swell = 1 + i * 0.08
					st.shake = i
					S.say(Q + UP * 4, "POMPA!", PUMP, 0.35)
				end, "bottiglia pompa")
			end
			G.after(1.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.corked = false
				st.shake = 0
				st.swell = 1
				S.show("label", B + UP * 6, { tx = "POP!", c = CORK, size = 1.2 })
				S.show("smoke", B + UP * 4, { c = CLOUD, n = 5 })
				local from = cork.Position
				S.fly(cork, from, P + UP * 1.5, 0.55, 9, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TAPPO!", c = CORK, size = 1.1 })
					S.hit(u, P, 3.5, 7 * k, { knock = 6, up = 8, stun = 0.6, fx = item.fx, bag = rec })
					S.fade(cork, 0.4)
				end, 3)
				for i = 1, 5 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = CLOUD, life = L - 1.25 })
				end
				local c0 = B + UP * 4
				st.cloud = c0
				S.anim(0.7, function(a)
					st.cloud = c0:Lerp(P + UP * 9, S.ease.inOut(a))
					st.cs = 0.4 + 0.6 * a
				end)
			end, "bottiglia pop")
			G.after(2.05, function()
				S.warn(P, 4, 0.6, c)
				S.say(P + UP * 12, "PIOVE!", c, 0.6)
				for i = 1, #puffs do
					puffs[i].Color = Color3.fromRGB(150, 155, 170)
				end
			end, "bottiglia nuvola")
			G.after(2.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fx("cloud", { c = c, pos = P + UP * 8, r = 4, time = 0.8 })
				S.show("glyphs", P + UP * 8, { tx = "|", c = c, mode = "rain", n = 10 })
				S.hit(u, P, 4, 5 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = rec })
			end, "bottiglia pioggia")
			G.after(3.5, function()
				S.fade(body, 0.4)
				S.fade(neck, 0.4)
				S.fade(barrel, 0.4)
				S.fade(rod, 0.4)
				S.fade(grip, 0.4)
				S.fade(hose, 0.4)
				for i = 1, #puffs do
					S.fade(puffs[i], 0.4)
				end
			end, "bottiglia fine")
		end,
	}
end
