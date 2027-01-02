-- BAGNOSCHIUMA (stella J, aura): la nuvola di schiuma che rallenta resta. In piu' attorno al nemico la schiuma fa
-- "BLUB BLUB" e sale una bolla di sapone... QUADRATA! "UNA BOLLA QUADRATA?!" (il cerchio e' l'avviso). La bolla
-- cubica trema e fa iridescenze, gli spigoli fanno "PLIN! PLIN! PLIN!" mentre cerca di arrotondarsi, poi di colpo
-- ci riesce, "BLOOP!", diventa tonda e lo spara in alto chiuso dentro, finche' "POP!": scoppia in una pioggia di bolle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(235, 248, 255)
	local BLUE = Color3.fromRGB(120, 200, 255)

	local function cube(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local cF = item.colors[2] or FOAM
		local P = S.ground(G.pos(e))
		local W = 6 * sz
		local L = 2.6
		local box = S.part({ size = Vector3.new(W, 0.2, W), color = c, mat = "Glass", transp = 0.6, life = L })
		local corners = {}
		for i = 1, 8 do
			corners[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cF, neon = true, life = L })
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(W, W, W), color = c, mat = "Glass", transp = 1, life = L })
		-- h: altezza del cubo; wob: tremito; round: diventata tonda; rise: quanto e' salita
		local st = { h = 0.2, wob = 0, round = false, rise = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local hue = (t * 0.6) % 1
			local tint = Color3.fromHSV(hue, 0.35, 1):Lerp(c, 0.4)
			if not st.round then
				local q = 1 + math.sin(t * 30) * 0.06 * st.wob
				box.Size = Vector3.new(W * q, st.h, W / q)
				box.CFrame = CFrame.new(P + UP * (st.h / 2)) * CFrame.Angles(0, math.sin(t * 4) * 0.1 * st.wob, 0)
				box.Color = tint
				for i = 1, 8 do
					local x = (i % 2 == 1) and -1 or 1
					local z = (((i - 1) % 4) < 2) and -1 or 1
					local y = (i <= 4) and 0 or 1
					corners[i].CFrame = box.CFrame * CFrame.new(x * W * q / 2, (y - 0.5) * st.h, z * W / q / 2)
				end
			else
				ball.Color = tint
				ball.CFrame = CFrame.new(P + UP * (W / 2 + st.rise))
			end
			return true
		end, L)
		S.show("props", P + UP, { mode = "ball", c = cF, c2 = c, n = 5, size = 0.5 })
		S.say(P + UP * 3, "BLUB BLUB...", cF, 0.4)
		S.warn(P, 3.6, 1.35, c)
		S.anim(0.4, function(a)
			st.h = 0.2 + (W - 0.2) * S.ease.out(a)
		end, function()
			S.show("label", P + UP * (W + 2), { tx = "UNA BOLLA QUADRATA?!", c = c, size = 1 })
		end)
		-- tre PLIN degli spigoli
		for i = 1, 3 do
			G.after(0.6 + (i - 1) * 0.22, function()
				if not (u.alive and box.Parent and not st.round) then
					return
				end
				st.wob = i
				local cp = corners[(i * 3) % 8 + 1].Position
				S.show("label", cp + UP, { tx = "PLIN!", c = cF, size = 0.7 })
				S.hit(u, P, 3.6, 1.5 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
			end, "bagnoschiuma plin")
		end
		S.seq({
			-- BLOOP! diventa tonda e lo spara su
			{ 1.35, function()
				if not (u.alive and box.Parent) then
					return
				end
				st.round = true
				box.Transparency = 1
				for i = 1, 8 do
					S.remove(corners[i])
				end
				ball.Transparency = 0.55
				S.show("label", P + UP * (W + 2), { tx = "BLOOP!", c = c, size = 1.3 })
				S.hit(u, P, 3.6, 5 * k, { knock = 4, up = 16, slow = 1.5, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					st.rise = 5 * S.ease.out(a)
				end)
				S.warn(P, 3.6, 0.6, c)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (W + 6), { tx = "POP!", c = cF, size = 1.3 })
				S.show("props", P + UP * (W / 2 + 5), { mode = "ball", c = cF, c2 = c, n = 12, size = 0.7 })
				S.fx("pop", { c = cF, pos = P + UP * (W / 2 + 5), r = W / 2 })
				S.hit(u, P, 3.6, 3 * k, { knock = 16, fx = item.fx, bag = bag })
				S.remove(ball)
				S.remove(box)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cube(ps, item)
		end,
	}
end
