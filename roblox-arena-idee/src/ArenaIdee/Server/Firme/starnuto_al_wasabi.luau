-- STARNUTO AL WASABI (stella P, force): le folate che respingono restano. Al primo uso e poi ogni tre un
-- ciuffetto di wasabi con gli occhietti ti salta sul naso: "PIZZICA...". Poi tre starnuti di fila, "ETCI!"
-- "ETCIU!" "ETCIUUUM!": ognuno sputa un ANELLO di vento verde che rotola sul prato come un cerchio da gioco
-- fino al nemico e gli cade attorno, come al lancio degli anelli. Al terzo, "CENTRO!": i tre anelli girano
-- come una trottola e lo sparano in aria. Il ciuffetto, imbarazzato: "SCUSATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(150, 220, 90)
	local DARK = Color3.fromRGB(30, 40, 30)
	local TX = { "ETCI!", "ETCIU!", "ETCIUUUM!" }

	local function sneeze(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.wasT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u) + d * 2.5)
		local L = 3.3
		local blob = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.9, 1.1), color = cG, life = L })
		local eye1 = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = DARK, life = L })
		local eye2 = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = DARK, life = L })
		local rings = {}
		for i = 1, 3 do
			local D = 4 + i
			rings[i] = {
				disc = S.part({ shape = "Cylinder", size = Vector3.new(0.35, D, D), color = c, neon = true, transp = 1, life = L }),
				bar = S.part({ size = Vector3.new(0.45, D - 0.4, 0.3), color = cG, neon = true, transp = 1, life = L }),
				rad = D / 2, pos = A, tilt = 0, roll = 0, spin = 0, spinV = 0, on = false,
			}
		end
		local st = { hop = 1.5 }
		S.loop(function(dt, t)
			if not blob.Parent then
				return false
			end
			blob.CFrame = S.face(G.pos(u) + UP * (1.8 + st.hop) + d * 0.9, d) * CFrame.Angles(0, 0, math.sin(t * 20) * 0.15)
			eye1.CFrame = blob.CFrame * CFrame.new(-0.25, 0.15, -0.45)
			eye2.CFrame = blob.CFrame * CFrame.new(0.25, 0.15, -0.45)
			for i = 1, 3 do
				local r = rings[i]
				if r.on then
					r.roll = r.roll + dt * 9 * (1 - r.tilt)
					r.spin = r.spin + dt * r.spinV
					local F = S.face(r.pos, d) * CFrame.Angles(0, r.spin, 0) * CFrame.Angles(0, 0, r.tilt * math.pi / 2) * CFrame.Angles(r.roll, 0, 0)
					r.disc.CFrame = F
					r.bar.CFrame = F
					r.disc.Transparency = 0.55
					r.bar.Transparency = 0.25
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.hop = 1.5 * (1 - S.ease.bounce(a))
		end)
		S.say(blob, "PIZZICA...", cG, 0.6)
		S.warn(P, 3.6, 1.35, c)
		S.part({ size = Vector3.new(2.4, 0.12, (P - A).Magnitude), cf = CFrame.lookAt((A + P) / 2 + UP * 0.1, P + UP * 0.1), color = c, neon = true, transp = 0.6, life = 1.4 })
		for i = 1, 3 do
			local r = rings[i]
			local T = 0.75 + (i - 1) * 0.3
			S.seq({
				{ T, function()
					if not (u.alive and blob.Parent) then
						return
					end
					S.say(G.pos(u) + UP * (4.5 + i * 0.6), TX[i], cG, 0.5)
					S.fx("cone", { c = c, dir = d, from = G.pos(u) + UP * 2, range = 6 })
					r.on = true
					S.anim(0.55, function(a)
						r.pos = A:Lerp(P, a) + UP * r.rad
					end)
				end },
				{ T + 0.55, function()
					local top = P + UP * r.rad
					local low = P + UP * (0.4 + (i - 1) * 1.1)
					S.anim(0.2, function(a)
						r.tilt = a
						r.pos = top:Lerp(low, a)
					end)
				end },
				{ T + 0.75, function()
					if not u.alive then
						return
					end
					S.fx("pulse", { c = c, pos = P + UP, r = r.rad })
					if i < 3 then
						S.hit(u, P, 3.6, 3 * k, { stun = 0.35, fx = item.fx, bag = bag })
					else
						S.show("label", P + UP * 7, { tx = "CENTRO!", c = cG, size = 1.2 })
						S.warn(P, 3.6, 0.55, c)
					end
				end },
			})
		end
		S.seq({
			{ 2.4, function()
				for i = 1, 3 do
					rings[i].spinV = 24
				end
				S.say(P + UP * 6, "VRRRR!", c, 0.4)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				for i = 1, 3 do
					local r = rings[i]
					local from = r.pos
					S.anim(0.4, function(a)
						r.pos = from + UP * (6 * a)
					end)
					S.fade(r.disc, 0.5)
					S.fade(r.bar, 0.5)
				end
				S.show("ring", P + UP, { c = c, r = 6 })
				S.hit(u, P, 3.6, 8 * k, { knock = 8, up = 30, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				S.say(blob, "SCUSATE!", cG, 0.4)
				S.fade(blob, 0.35)
				S.fade(eye1, 0.35)
				S.fade(eye2, 0.35)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.wasT or 0) then
				return
			end
			sneeze(ps, item, w)
		end,
	}
end
