-- COSTUME DA BAGNO (stella Q, aura): il tuffo a bomba che schizza via tutti resta. In piu' fra te e il nemico
-- spunta un TRAMPOLINO DA TUFFI e in punta salta su GOCCIOLINA, una goccia d'acqua con cuffia e occhialini:
-- "PRONTI?". Rimbalza sulla tavola, "BOING... BOING...", poi fa una capriola e piomba a bomba sul nemico (il
-- cerchio avvisa): "SPLAAASH!", e dall'alto spuntano i cartelli dei giudici: "10!", "10!", "9,5!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AQUA = Color3.fromRGB(80, 180, 255)
	local YELLOW = Color3.fromRGB(255, 220, 60)
	local DARK = Color3.fromRGB(30, 40, 60)
	local BOARD = Color3.fromRGB(240, 240, 235)
	local VOTES = { "10!", "10!", "9,5!" }

	local function go(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local c1 = item.colors[1] or AQUA
		local c2 = item.colors[2] or YELLOW
		local water = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = P - d * 8
		local L = 3.1
		local post = S.part({ size = Vector3.new(1.2, 6, 1.2), cf = CFrame.new(B + UP * 3), color = BOARD, life = L })
		local board = S.part({ size = Vector3.new(1.6, 0.3, 6), color = c1, life = L })
		local drop = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.4, 2.2) * sz, color = c1, transp = 0.2, mat = "Glass", life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.2, 1.9) * sz, color = c2, life = L })
		local gl = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.4) * sz, color = DARK, life = L })
		local gr = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.4) * sz, color = DARK, life = L })
		local F = CFrame.lookAt(B, B + d)
		local st = { bend = 0, pos = nil, flip = 0 }
		local tipOf = function()
			return (CFrame.new(B + UP * 6) * (F - F.Position) * CFrame.Angles(-st.bend, 0, 0) * CFrame.new(0, 0, -5.5)).Position
		end
		S.loop(function()
			if not board.Parent then
				return false
			end
			board.CFrame = CFrame.new(B + UP * 6) * (F - F.Position) * CFrame.Angles(-st.bend, 0, 0) * CFrame.new(0, 0, -3)
			local p = st.pos or (tipOf() + UP * 1.4 * sz)
			local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(-st.flip, 0, 0)
			drop.CFrame = cf
			cap.CFrame = cf * CFrame.new(0, 0.75 * sz, 0)
			gl.CFrame = cf * CFrame.new(-0.45 * sz, 0.25 * sz, -0.95 * sz)
			gr.CFrame = cf * CFrame.new(0.45 * sz, 0.25 * sz, -0.95 * sz)
			return true
		end, L)
		S.fx("spawn", { c = c1, pos = B, r = 3 })
		S.say(drop, "PRONTI?", c2, 0.7)
		S.warn(P, 5 * sz, 1.3, water)
		S.seq({
			{ 0.4, function()
				S.anim(0.7, function(a)
					local b = math.abs(math.sin(a * math.pi * 2))
					st.bend = -0.18 * (1 - b)
					st.pos = tipOf() + UP * (1.4 * sz + b * 2.5)
				end)
				S.show("label", B + UP * 10, { tx = "BOING... BOING...", c = c1, size = 0.9 })
			end },
			{ 1.1, function()
				st.bend = 0.12
				local from = st.pos or tipOf()
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P + UP * 1.2, a) + UP * (6 * 4 * a * (1 - a))
					st.flip = a * math.pi * 2
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = water, size = 1.4 })
					S.fx("geyser", { c = water, pos = P, r = 5 * sz })
					S.show("ring", P + UP * 0.3, { c = water, r = 8 })
					S.hit(u, P, 5 * sz, 10 * k, { knock = 32, up = 20, fx = item.fx, bag = bag })
					drop.Transparency = 1
					cap.Transparency = 1
					gl.Transparency = 1
					gr.Transparency = 1
					local s = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 3 do
						G.after(0.15 * i, function()
							S.say(B + s * ((i - 2) * 3) + UP * 9, VOTES[i], (i == 3) and c2 or Color3.fromRGB(255, 255, 255), 1)
						end, "costume voto")
					end
				end)
			end },
			{ 2.4, function()
				S.fade(post, 0.4)
				S.fade(board, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "costume_da_bagno")
		end,
	}
end
