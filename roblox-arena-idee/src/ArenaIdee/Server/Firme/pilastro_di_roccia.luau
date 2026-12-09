-- PILASTRO DI ROCCIA (stella M, strike): accanto al nemico spunta da terra una colonna di pietra altissima,
-- "BRRRUM!", solida e immobile. Arriva svolazzando una FARFALLINA, si posa in cima... "PLIN.". La colonna
-- scricchiola "CRIIIC...", barcolla (per terra si accende la corsia della caduta) e crolla dritta sul
-- nemico: "PATAPUM!". La farfallina vola via tranquilla: "OPS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(140, 135, 125)
	local DARK = Color3.fromRGB(95, 90, 85)
	local WING = Color3.fromRGB(255, 120, 200)

	local function pillar(rec, u, spot)
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STONE
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 13 * math.clamp(item.size or 1, 0.8, 1.5)
		local B = P - side * 7
		local axis = UP:Cross(side)
		local L = 3.9
		local col = S.part({ size = Vector3.new(3, 1, 3), color = cS, mat = "Slate", life = L })
		local cap = S.part({ size = Vector3.new(4, 0.9, 4), color = cD, mat = "Slate", life = L })
		local plinth = S.part({ size = Vector3.new(4.2, 1, 4.2), cf = CFrame.new(B + UP * 0.5), color = cD, mat = "Slate", life = L })
		local body = S.part({ size = Vector3.new(0.25, 0.25, 0.9), color = Color3.fromRGB(40, 30, 30), life = L })
		local wl = S.part({ size = Vector3.new(1, 0.08, 0.9), color = WING, neon = true, life = L })
		local wr = S.part({ size = Vector3.new(1, 0.08, 0.9), color = WING, neon = true, life = L })
		local st = { ang = 0, grow = 0, bpos = G.pos(u) + UP * 5, flap = 1 }
		local function top()
			return B + (CFrame.fromAxisAngle(axis, st.ang) * Vector3.new(0, H * st.grow + 1.2, 0))
		end
		S.loop(function(dt, t)
			if not col.Parent then
				return false
			end
			local rot = CFrame.new(B + UP * 1) * CFrame.fromAxisAngle(axis, st.ang)
			local h = math.max(0.2, H * st.grow)
			col.Size = Vector3.new(3, h, 3)
			col.CFrame = rot * CFrame.new(0, h / 2, 0)
			cap.CFrame = rot * CFrame.new(0, h + 0.45, 0)
			local bcf = CFrame.lookAt(st.bpos, st.bpos + d)
			local f = math.sin(t * 30) * 0.9 * st.flap
			body.CFrame = bcf
			wl.CFrame = bcf * CFrame.Angles(0, 0, f) * CFrame.new(-0.55, 0, 0)
			wr.CFrame = bcf * CFrame.Angles(0, 0, -f) * CFrame.new(0.55, 0, 0)
			return true
		end, L)
		S.fx("uproot", { pos = B, r = 3 })
		S.show("label", B + UP * 6, { tx = "BRRRUM!", c = cS, size = 1.1 })
		S.anim(0.45, function(a)
			st.grow = S.ease.back(a)
		end)
		S.seq({
			{ 0.4, function()
				local from = st.bpos
				S.anim(0.9, function(a)
					local to = top() + UP * 0.4
					st.bpos = from:Lerp(to, a) + UP * math.sin(a * math.pi * 3) * 1.2
				end)
			end },
			{ 1.35, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.flap = 0.15
				S.say(body, "PLIN.", WING, 0.5)
				S.say(cap, "CRIIIC...", cS, 0.8)
				-- corsia della caduta
				local tip = B + side * (H + 1.5)
				local mid = (B + tip) / 2 + UP * 0.08
				S.part({ size = Vector3.new(3.4, 0.08, H), cf = CFrame.lookAt(mid, mid + side), color = c, neon = true, transp = 0.5, life = 0.95 })
				S.warn(P, 3.5, 0.95, c)
				S.anim(0.55, function(a)
					st.ang = math.sin(a * math.pi * 3) * 0.06
					st.bpos = top() + UP * 0.4
				end)
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.flap = 1
				local from = st.bpos
				S.anim(0.6, function(a)
					st.bpos = from + UP * (a * 6) - side * (a * 5)
				end)
				S.anim(0.4, function(a)
					st.ang = (math.pi / 2 - 0.06) * a * a
				end)
			end },
			{ 2.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local tip = B + side * (H + 1.5)
				S.show("label", P + UP * 6, { tx = "PATAPUM!", c = cS, size = 1.4 })
				S.fx("quake", { pos = P, r = 6 })
				S.shake(P, 0.6)
				S.line(u, B + side * 2, tip, 3.5, 11 * k, { knock = 22, up = 8, stun = 0.8, fx = item.fx, bag = rec })
				S.say(body, "OPS!", WING, 0.6)
			end },
			{ 3.2, function()
				S.fade(col, 0.5)
				S.fade(cap, 0.5)
				S.fade(plinth, 0.5)
				S.fade(body, 0.4)
				S.fade(wl, 0.4)
				S.fade(wr, 0.4)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			G.after(0.25, function()
				if S.alive(rec) and u.alive then
					pillar(rec, u, spot)
				end
			end, "pilastro di roccia")
		end,
	}
end
