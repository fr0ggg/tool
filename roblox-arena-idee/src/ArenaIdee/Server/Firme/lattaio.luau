-- LATTAIO (stella K, throw): le bottiglie di latte che rallentano partono come sempre. Al primo lancio e poi
-- ogni quattro, "CONSEGNA A DOMICILIO!": attorno al nemico saltellano quattro bottiglie di vetro col tappo
-- colorato e si mettono in fila come davanti alla porta (il cerchio e' l'avviso). I tappi saltano, "POP!",
-- e quattro schizzi di latte lo inzuppano e lo rallentano. Poi dall'alto arriva il BIDONE del latte: "DLONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MILK = Color3.fromRGB(250, 250, 245)
	local CAP = Color3.fromRGB(80, 160, 230)
	local TIN = Color3.fromRGB(200, 205, 210)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function deliver(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cM = item.colors[1] or MILK
		local cC = item.colors[2] or CAP
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local L = 3
		S.say(u.model, "CONSEGNA A DOMICILIO!", cC, 0.8)
		S.warn(P, 4, 1.1, c)
		local bottles = {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + math.pi / 4
			local v = Vector3.new(math.cos(a), 0, math.sin(a))
			local q = P + v * 3.5
			local body = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.3, 1.3), color = cM, mat = "Glass", transp = 0.1, life = L })
			local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = cC, life = L })
			bottles[i] = { body = body, cap = cap, q = q, v = v }
			local from = G.pos(u) + UP * 2
			S.anim(0.45, function(t)
				local pos = from:Lerp(q, t) + UP * (1.2 + math.abs(math.sin(t * math.pi * 2)) * 3)
				body.CFrame = CFrame.new(pos) * VERT
				cap.CFrame = CFrame.new(pos + UP * 1.35) * VERT
			end)
		end
		S.seq({
			{ 0.6, function()
				for i = 1, 4 do
					local b = bottles[i]
					G.after((i - 1) * 0.1, function()
						if not b.cap.Parent then
							return
						end
						S.say(b.body, "POP!", cC, 0.4)
						S.fly(b.cap, b.cap.Position, b.cap.Position + UP * 6 + b.v * 2, 0.5, 2, function()
							S.fade(b.cap, 0.2)
						end, 3)
						local top = b.q + UP * 2.6
						local jet = S.part({ size = Vector3.new(0.5, 0.5, 3.6), cf = CFrame.lookAt((top + P + UP) / 2, P + UP), color = cM, neon = true, transp = 0.2, life = 0.6 })
						S.fade(jet, 0.5)
					end, "lattaio tappo")
				end
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH DI LATTE!", c = cM, size = 1 })
				S.show("props", P + UP * 2, { mode = "ball", c = cM, n = 10, size = 0.4 })
				S.hit(u, P, 4, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
				for i = 1, 4 do
					S.fade(bottles[i].body, 0.6)
				end
			end },
			{ 1.3, function()
				P = S.ground(G.pos(e))
				S.warn(P, 4.5, 0.75, TIN)
				-- il bidone: corpo, collo e coperchio, che cade dal cielo
				local can = S.part({ shape = "Cylinder", size = Vector3.new(4, 3, 3), color = item.colors[3] or TIN, mat = "Metal", life = 1.8 })
				local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2, 2), color = TIN, mat = "Metal", life = 1.8 })
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = cC, mat = "Metal", life = 1.8 })
				S.anim(0.75, function(a)
					local y = 18 - 16 * a * a
					can.CFrame = CFrame.new(P + UP * y) * VERT
					neck.CFrame = CFrame.new(P + UP * (y + 2.6)) * VERT
					lid.CFrame = CFrame.new(P + UP * (y + 3.3)) * VERT
				end, function()
					G.after(0.4, function()
						S.fade(can, 0.4)
						S.fade(neck, 0.4)
						S.fade(lid, 0.4)
					end, "lattaio bidone via")
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "DLONG!", c = TIN, size = 1.4 })
				S.fx("thud", { pos = P, r = 4.5 })
				S.shake(P, 0.8)
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 9, 9), cf = CFrame.new(P + UP * 0.08) * VERT, color = cM, transp = 0.2, life = 1.5 })
				S.hit(u, P, 4.5, 8 * k, { knock = 18, stun = 0.6, slow = 2, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			deliver(ps, item, w)
		end,
	}
end
