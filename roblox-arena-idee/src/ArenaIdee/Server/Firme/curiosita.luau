-- CURIOSITA (stella K, force): la calamita dei curiosi normale resta. Al primo colpo e poi ogni 3, dietro
-- al nemico spunta una COSA MISTERIOSA coperta da un telo viola, che si agita e borbotta: "NON SBIRCIARE!".
-- Lui, troppo curioso, viene tirato a guardare ("COS'E'?") mentre a terra si accende il cerchio. Il telo
-- vola via, "TA-DAAN!": sotto c'e' un PUNTO INTERROGATIVO gigante che gli crolla addosso: "BONK!", e resta confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function reveal(ps, item)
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
		local cloth = item.colors[2] or Color3.fromRGB(140, 70, 200)
		local cQ = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local dU = G.flatDir(G.pos(u), P)
		local Q = S.ground(P + dU * 3.5 * sz)
		local F = S.face(Q, -dU)
		local L = 3.2
		-- il punto interrogativo: { parte, posizione locale, angolo }
		local function mk(size, x, y, rz, shape)
			return { p = S.part({ size = size * sz, color = cQ, neon = true, shape = shape, transp = 1, life = L }), o = Vector3.new(x, y, 0) * sz, rz = rz or 0 }
		end
		local qm = {
			mk(Vector3.new(1.1, 1.1, 1.1), 0, 0.6, 0, "Ball"),
			mk(Vector3.new(0.8, 1.8, 0.8), 0, 2.4, 0),
			mk(Vector3.new(0.8, 1.7, 0.8), 0.6, 3.9, -0.7),
			mk(Vector3.new(0.8, 1.8, 0.8), 1.5, 5.3, 0),
			mk(Vector3.new(2.8, 0.8, 0.8), 0.4, 6.5, 0),
			mk(Vector3.new(0.8, 1.1, 0.8), -0.8, 5.9, 0),
		}
		local drape = S.part({ shape = "Cylinder", size = Vector3.new(5, 4.4, 4.4) * sz, color = cloth, mat = "Fabric", life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(4.6, 4.6, 4.6) * sz, color = cloth, mat = "Fabric", life = L })
		local st = { y = -6, wig = 0, tip = 0, cy = 0, cspin = 0 }
		S.loop(function(dt, t)
			if st.done or not dome.Parent then
				return false
			end
			local B = F * CFrame.new(0, st.y * sz, 0)
			local W = B * CFrame.Angles(-st.tip, 0, 0)
			for i = 1, #qm do
				local q = qm[i]
				q.p.CFrame = W * CFrame.new(q.o) * CFrame.Angles(0, 0, q.rz)
			end
			local wob = math.sin(t * 22) * st.wig
			local C = B * CFrame.new(0, st.cy, 0) * CFrame.Angles(wob * 0.15, st.cspin, wob * 0.2)
			drape.CFrame = C * CFrame.new(0, 2.5 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			dome.CFrame = C * CFrame.new(0, 5 * sz, 0)
			return t < L
		end, L)
		S.anim(0.35, function(a)
			st.y = -6 + 6 * S.ease.out(a)
		end)
		S.say(dome, "NON SBIRCIARE!", cloth, 0.9)
		S.show("glyphs", Q + UP * 9 * sz, { tx = "?", c = GOLD, mode = "orbit", n = 4 })
		-- i curiosi vengono tirati verso il telo
		local nextPull = 0.35
		S.loop(function(dt, t)
			if not (u.alive and dome.Parent) then
				return false
			end
			if t >= nextPull then
				nextPull = t + 0.25
				local list = S.targets(u.team, Q, 16)
				for i = 1, #list do
					local o = list[i].u
					local v = P - G.pos(o)
					if Vector3.new(v.X, 0, v.Z).Magnitude > 1.5 then
						G.knock(o, G.flatDir(G.pos(o), P) * 16)
					end
				end
			end
			return t < 1.3
		end, 1.4)
		S.seq({
			{ 0.5, function()
				st.wig = 1
				S.say(P + UP * 7, "COS'E'?", GOLD, 0.6)
			end },
			{ 0.6, function()
				S.warn(P, 4.5 * sz, 0.85, cQ)
			end },
			{ 1.15, function()
				if not (u.alive and dome.Parent) then
					return
				end
				st.wig = 0
				for i = 1, #qm do
					qm[i].p.Transparency = 0
				end
				S.show("label", Q + UP * 9, { tx = "TA-DAAN!", c = GOLD, size = 1.3 })
				S.show("confetti", Q + UP * 6, { c = GOLD, c2 = cloth, n = 10 })
				S.anim(0.4, function(a)
					st.cy = a * 9 * sz
					st.cspin = a * 5
				end, function()
					S.fade(drape, 0.2)
					S.fade(dome, 0.2)
				end)
			end },
			{ 1.2, function()
				if not (u.alive and dome.Parent) then
					return
				end
				S.anim(0.25, function(a)
					st.tip = (math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "BONK!", c = GOLD, size = 1.4 })
					S.shake(P, 0.7)
					local _, list = S.hit(u, P, 4.5 * sz, 9 * k, { knock = 40, up = 10, fx = item.fx, bag = bag })
					for n = 1, #(list or {}) do
						S.status(list[n].u, "confuse", 1.2, 1, u)
					end
				end)
			end },
			{ 2.4, function()
				st.done = true
				for i = 1, #qm do
					S.fade(qm[i].p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			reveal(ps, item)
		end,
	}
end
