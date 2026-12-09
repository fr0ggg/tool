-- CANNA DA PESCA (stella G, arma): l'amo che tira a riva resta. Al primo lancio e poi ogni quarto il
-- galleggiante bianco e rosso plana accanto al nemico e fa "BLUB... BLUB..." (cerchio azzurro = avviso).
-- Poi "ABBOCCATO!": tiri la lenza e da sotto i suoi piedi schizza fuori la pesca del giorno, ma non e' un
-- pesce: uno scarpone, un copertone o una lattina, che lo lancia in aria e ti ricade ai piedi. "BAH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LINE = Color3.fromRGB(235, 235, 235)
	local RED = Color3.fromRGB(220, 40, 40)
	local WATER = Color3.fromRGB(90, 180, 255)
	local CATCH = {
		{ "shoe", "boot", Color3.fromRGB(110, 75, 45), "UNO SCARPONE?!" },
		{ "tire", "tire", Color3.fromRGB(40, 40, 45), "UN COPERTONE?!" },
		{ "can", "tin", Color3.fromRGB(190, 60, 60), "UNA LATTINA?!" },
	}

	local function cast(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local wc = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 45)
		local tip = G.pos(u) + UP * 3
		local P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + S.dir(u, ps.aim) * 14)
		local d = G.flatDir(G.pos(u), P)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		local bob = P - d * 1.5 + Vector3.new(-d.Z, 0, d.X) * 1.5
		S.say(u.model, "ZIIING!", LINE, 0.5)
		local float = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = RED, mat = "SmoothPlastic", life = 2.2, pos = tip })
		local cap = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = LINE, mat = "SmoothPlastic", life = 2.2, pos = tip })
		local line = S.part({ size = Vector3.new(0.06, 0.06, 1), color = LINE, life = 2.2 })
		local landed, pull = false, false
		S.fly(float, tip, bob + UP * 0.3, 0.35, 5, function()
			landed = true
			S.fx("drop", { c = wc, pos = bob })
		end)
		S.loop(function(dt, t)
			if pull or not float.Parent then
				return false
			end
			if landed then
				float.CFrame = CFrame.new(bob + UP * (0.3 + math.abs(math.sin(t * 7)) * 0.35))
			end
			cap.CFrame = float.CFrame * CFrame.new(0, 0.45, 0)
			local a = (u.root and u.root.Parent) and (G.pos(u) + UP * 3) or tip
			local b = float.Position
			line.Size = Vector3.new(0.06, 0.06, math.max(0.1, (b - a).Magnitude))
			line.CFrame = CFrame.lookAt((a + b) / 2, b)
			return t < 2
		end, 2.1)
		S.warn(P, 3.5, 0.95, wc)
		S.say(bob + UP * 3, "BLUB... BLUB...", wc, 0.8)
		S.show("ring", bob, { c = wc, r = 2, n = 2 })
		G.after(0.95, function()
			pull = true
			S.remove(float)
			S.remove(cap)
			S.remove(line)
			if not (u.alive and w.item == item) then
				return
			end
			local pick = CATCH[math.random(1, #CATCH)]
			local junk = S.prop(pick[1], pick[2], { pick[3], pick[3] }, 2.2)
			S.remove(junk, 2.2)
			S.show("label", P + UP * 5, { tx = "ABBOCCATO!", c = wc, size = 1.2 })
			S.fx("geyser", { c = wc, pos = P, r = 3 })
			S.hit(u, P, 3.5, 11 * k, { knock = 10, up = 45, fx = item.fx, bag = w })
			local home = S.ground(G.pos(u) + d * 2) + UP * 0.6
			S.fly(junk, P + UP * 0.5, home, 0.9, 16, function()
				S.say(home + UP * 2, pick[4], LINE, 0.9)
				S.fx("thud", { pos = home, r = 1.5 })
				G.after(0.4, function()
					if u.alive then
						S.say(u.model, "BAH!", RED, 0.6)
					end
					S.fade(junk, 0.4)
				end, "pesca")
			end, 2)
		end, "pesca")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return cast(ps, item, w)
		end,
	}
end
