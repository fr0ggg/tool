-- GERMI (stella L, shoot): i microbi che cercano i nemici col radar restano. Al primo colpo e poi ogni
-- quattro, cinque germetti verdi con gli occhioni saltano fuori e fanno il TRENINO tutto attorno al nemico,
-- saltellando "BLOB BLOB BLOB!" (il cerchio e' l'avviso). Poi si prendono per mano e si stringono addosso a
-- lui in un ABBRACCIO APPICCICOSO che lo incolla, "SQUISH!", e scappano via ridacchiando: "IHIHIH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 160, 60)
	local LIME = Color3.fromRGB(170, 240, 80)
	local EYE = Color3.fromRGB(255, 255, 255)
	local N = 5

	local function conga(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.congaBusy = G.now() + 3
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local cL = item.colors[2] or LIME
		local c = G.fxColor(item.fx, cL)
		G.after(0.12, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 60)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local R = 6
			local from = G.pos(u) + UP * 2
			local blobs = {}
			for i = 1, N do
				blobs[i] = {
					body = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.5, 1.7), color = (i % 2 == 0) and cL or cG, mat = "SmoothPlastic", life = 2.8, cf = CFrame.new(from) }),
					e1 = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = EYE, life = 2.8 }),
					e2 = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = EYE, life = 2.8 }),
				}
			end
			local st = { fly = 0, r = R, spin = 0, hop = 1, out = 0, on = true }
			S.loop(function(dt, t)
				if not (st.on and blobs[1].body.Parent) then
					return false
				end
				st.spin = st.spin + dt * 4 * st.hop
				for i = 1, N do
					local b = blobs[i]
					local a = st.spin + (i - 1) * math.pi * 2 / N
					local rr = st.r + st.out * (8 + i)
					local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * rr
					local hop = math.abs(math.sin(t * 10 + i)) * 1.2 * st.hop
					local p = from:Lerp(ring, st.fly) + UP * (0.8 + hop + math.sin(st.fly * math.pi) * 4)
					-- guardano avanti lungo il cerchio (il trenino)
					local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
					local cf = CFrame.lookAt(p, p + tan)
					b.body.CFrame = cf
					b.e1.CFrame = cf * CFrame.new(-0.35, 0.3, -0.7)
					b.e2.CFrame = cf * CFrame.new(0.35, 0.3, -0.7)
				end
				return t < 2.8
			end, 2.8)
			S.anim(0.4, function(a)
				st.fly = a
			end)
			S.say(blobs[1].body, "BLOB BLOB BLOB!", cL, 0.9)
			S.warn(P, R, 1.2, c)
			S.seq({
				{ 0.9, function()
					S.show("bubble", P + UP * 3, { tx = "TRENINO!", c = cL })
				end },
				{ 1.2, function()
					S.anim(0.2, function(a)
						st.r = R - (R - 1.3) * a
						st.hop = 1 - a
					end)
				end },
				{ 1.4, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SQUISH!", c = cL, size = 1.3 })
					S.say(P + UP * 8, "ABBRACCIO APPICCICOSO!", cG, 0.9)
					S.fx("pop", { c = cL, pos = P + UP * 2, r = 3 })
					local _, list = S.hit(u, P, R, 10 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.4, 1, u)
						S.show("tint", list[i].u, { c = cL, dur = 1.4 })
					end
				end },
				{ 1.8, function()
					S.say(blobs[3].body, "IHIHIH!", cL, 0.7)
					st.hop = 1
					S.anim(0.6, function(a)
						st.out = a
					end)
					for i = 1, N do
						S.fade(blobs[i].body, 0.6)
						S.fade(blobs[i].e1, 0.6)
						S.fade(blobs[i].e2, 0.6)
					end
				end },
				{ 2.6, function()
					st.on = false
				end },
			})
		end, "germi")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.congaBusy or 0) then
				return
			end
			conga(ps, item, w)
		end,
	}
end
