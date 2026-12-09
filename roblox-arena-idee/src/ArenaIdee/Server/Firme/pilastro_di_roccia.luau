-- PILASTRO DI ROCCIA (stella M, strike): accanto al nemico spunta da terra una colonna di pietra altissima,
-- "BRRRUM!", con una scanalatura che le gira attorno a spirale come una pista per biglie. In cima compare
-- una grossa PALLA DI PIETRA: "PLOP." Scende rotolando lungo la spirale, "RRRRRR...", sempre piu' veloce,
-- giro dopo giro; in fondo c'e' il trampolino di sasso: la palla salta (cerchio = avviso) e piomba sul
-- nemico: "TOC!". La colonna, soddisfatta, torna sottoterra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(140, 135, 125)
	local DARK = Color3.fromRGB(95, 90, 85)
	local TURNS = 3
	local GROOVES = 9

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
		local H = 12 * math.clamp(item.size or 1, 0.8, 1.4)
		local B = S.ground(P - side * 7)
		local R = 2.5
		local L = 3.8
		local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 3.4, 3.4), color = cS, mat = "Slate", life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 4.2, 4.2), color = cD, mat = "Slate", life = L })
		local grooves = {}
		for i = 1, GROOVES do
			grooves[i] = S.part({ size = Vector3.new(1.6, 0.35, 0.6), color = cD, mat = "Slate", life = L })
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cS, mat = "Slate", life = L, cf = CFrame.new(B - UP * 5) })
		-- giro della spirale (s = 0 in cima, 1 in fondo)
		local function spiral(s, h)
			local th = s * TURNS * 2 * math.pi
			return B + UP * (1 + (h - 1.5) * (1 - s)) + (side * math.cos(th) + d * math.sin(th)) * R
		end
		local st = { grow = 0, bp = nil }
		S.loop(function(dt, t)
			if not col.Parent then
				return false
			end
			local h = math.max(0.3, H * st.grow)
			col.Size = Vector3.new(h, 3.4, 3.4)
			col.CFrame = CFrame.new(B + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			cap.CFrame = CFrame.new(B + UP * (h + 0.4)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, GROOVES do
				local s = (i - 0.5) / GROOVES
				local p = spiral(s, h) - UP * 1
				local q = spiral(s + 0.02, h) - UP * 1
				grooves[i].CFrame = CFrame.lookAt(p, q) * CFrame.Angles(0, math.pi / 2, 0)
			end
			if st.bp then
				ball.CFrame = CFrame.new(st.bp) * CFrame.Angles(t * 9, 0, t * 5)
			end
			return true
		end, L)
		S.fx("uproot", { pos = B, r = 3 })
		S.show("label", B + UP * 6, { tx = "BRRRUM!", c = cS, size = 1.1 })
		S.anim(0.45, function(a)
			st.grow = S.ease.back(a)
		end)
		local exit
		S.seq({
			{ 0.5, function()
				st.bp = B + UP * (H + 1.8)
				S.say(st.bp + UP * 1.5, "PLOP.", cS, 0.4)
			end },
			{ 0.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(B + UP * (H * 0.6), "RRRRRR...", cS, 0.9)
				S.warn(P, 3.5, 1.3, c)
				local from = st.bp
				S.anim(1.0, function(a)
					local s = a * a
					local p = spiral(s, H)
					if a < 0.12 then
						p = from:Lerp(p, a / 0.12)
					end
					st.bp = p
				end, function()
					exit = st.bp
				end)
			end },
			{ 1.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", B + UP * 3, { tx = "HOP!", c = cD, size = 0.9 })
				local a0 = exit or st.bp
				S.anim(0.3, function(a)
					st.bp = a0:Lerp(P + UP * 1, a) + UP * 5 * 4 * a * (1 - a)
				end)
			end },
			{ 2.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = cS, size = 1.4 })
				S.fx("quake", { pos = P, r = 5 })
				S.shake(P, 0.6)
				S.hit(u, P, 3.8, 11 * k, { knock = 20, up = 10, stun = 0.8, fx = item.fx, bag = rec })
				local a0 = st.bp
				S.anim(0.5, function(a)
					st.bp = a0 + d * 6 * a + UP * 3 * math.sin(a * math.pi)
				end, function()
					S.fade(ball, 0.3)
				end)
			end },
			{ 2.7, function()
				S.anim(0.6, function(a)
					st.grow = 1 - a
				end, function()
					S.fade(col, 0.2)
					S.fade(cap, 0.2)
					for i = 1, GROOVES do
						S.fade(grooves[i], 0.2)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
