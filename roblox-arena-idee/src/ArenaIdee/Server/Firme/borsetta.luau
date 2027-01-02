-- BORSETTA (stella R, melee): le borsettate che fanno volare restano. Al primo colpo e poi ogni quattro la
-- borsetta diventa una BORSA MAGICA SENZA FONDO: si spalanca sopra il nemico e una manina ci fruga dentro,
-- "DOV'E'... DOV'E'...", tirando fuori roba a caso che gli cade addosso (il cerchio avvisa): un ombrello che si
-- apre "PUF!", una paperella di gomma "QUIK!", un gomitolo "TOC!". Poi "TROVATO!": dalla borsetta esce un
-- CASTELLO GONFIABILE intero, che si gonfia proprio sotto di lui, "FSSSH!", e lo fa rimbalzare in alto: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(235, 70, 160)
	local GOLD = Color3.fromRGB(240, 200, 80)
	local SKIN = Color3.fromRGB(240, 200, 170)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local BLUE = Color3.fromRGB(80, 150, 240)
	local RED = Color3.fromRGB(230, 70, 60)

	local function rummage(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.purseT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or FUCHSIA
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.2
		local B = P - d * 3 + UP * 9
		local body = S.part({ size = Vector3.new(4.2, 3, 1.8), color = c1, mat = "Fabric", life = L })
		local flap = S.lid(body, { size = Vector3.new(4.3, 0.3, 1.9), pos = Vector3.new(0, 1.6, 0), color = c2, hinge = Vector3.new(0, 0, 0.9) })
		local handle = S.part({ size = Vector3.new(3, 0.3, 0.3), color = c2, mat = "Metal", life = L })
		local hand = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = SKIN, life = L })
		local st = { shake = 0, hand = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = CFrame.lookAt(B, B + d) * CFrame.Angles(0, 0, math.sin(t * 22) * st.shake)
			body.CFrame = cf
			handle.CFrame = cf * CFrame.new(0, 3.2, 0)
			hand.CFrame = cf * CFrame.new(math.sin(t * 9) * 0.8, 1.6 + st.hand, 0)
			return true
		end, L)
		if flap and flap.open then
			flap:open(0.3, 100)
		end
		S.say(B + UP * 4, "DOV'E'... DOV'E'...", c2, 0.9)
		S.warn(P, 3.2, 1.9, c)
		st.shake = 0.08
		-- tre oggetti a caso: ognuno vola su dalla borsa e ricade sul nemico
		local function toss(at, parts, txt, col)
			S.seq({
				{ at - 0.45, function()
					st.hand = 1.2
					for i = 1, #parts do
						local off = UP * (1.5 + (i - 1) * 0.9)
						S.fly(parts[i], B + off, P + off, 0.45, 5, nil, 1)
						S.remove(parts[i], 0.9)
					end
				end },
				{ at, function()
					st.hand = 0
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = txt, c = col, size = 0.9 })
					S.hit(u, P, 3.2, 2 * k, { knock = 3, fx = item.fx, bag = bag })
				end },
			})
		end
		local hid = CFrame.new(B)
		local umb = { S.part({ size = Vector3.new(0.2, 2.6, 0.2), color = Color3.fromRGB(60, 60, 60), cf = hid, life = L }), S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.6, 3.6), color = BLUE, cf = hid, life = L }) }
		local duck = { S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = YELLOW, cf = hid, life = L }), S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = YELLOW, cf = hid, life = L }) }
		local yarn = { S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = RED, mat = "Fabric", cf = hid, life = L }) }
		toss(0.75, umb, "PUF!", BLUE)
		toss(1.15, duck, "QUIK!", YELLOW)
		toss(1.55, yarn, "TOC!", RED)
		-- il castello gonfiabile
		local castle = {}
		castle[1] = S.part({ size = Vector3.new(1, 1, 1), color = c1, cf = hid, life = L, transp = 1 })
		for i = 1, 4 do
			castle[i + 1] = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = (i % 2 == 0) and c2 or BLUE, cf = hid, life = L, transp = 1 })
		end
		S.seq({
			{ 1.7, function()
				st.shake = 0.2
				S.say(B + UP * 4, "TROVATO!", c1, 0.6)
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 2.05, function()
				S.say(P + UP * 3, "FSSSH!", c2, 0.4)
				for i = 1, 5 do
					castle[i].Transparency = 0
				end
				S.anim(0.5, function(a)
					local g = math.max(0.05, S.ease.back(a))
					castle[1].Size = Vector3.new(8, 2.4, 8) * g
					castle[1].CFrame = CFrame.new(P + UP * 1.2 * g)
					for i = 1, 4 do
						local ang = i * math.pi / 2 + math.pi / 4
						local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4.6 * g
						castle[i + 1].Size = Vector3.new(4.5, 2, 2) * g
						castle[i + 1].CFrame = CFrame.new(P + off + UP * 2.2 * g) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "BOING!", c = c1, size = 1.4 })
				S.hit(u, P, 4.5, 8 * k, { knock = 4, up = 42, fx = item.fx, bag = bag })
				st.shake = 0
				if flap and flap.close then
					flap:close(0.2)
				end
			end },
			{ 2.85, function()
				S.fade(body, 0.3)
				S.fade(handle, 0.3)
				S.fade(hand, 0.3)
				for i = 1, 5 do
					S.fade(castle[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.purseT or 0) then
				return
			end
			G.after(0.1, function()
				rummage(ps, item, w)
			end, "borsetta")
		end,
	}
end
