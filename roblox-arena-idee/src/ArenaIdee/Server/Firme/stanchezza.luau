-- STANCHEZZA (stella K, strike): il cerchio che fa crollare dal sonno resta. In piu' sopra la tua testa
-- compare una BATTERIA gigante con quattro tacche verdi che si spengono una alla volta ("UFF...",
-- "UFFA...", "NON CE LA FACCIO..."). Quando e' a zero: "TE LA PASSO!". La lanci ad arco sul nemico (il
-- cerchio a terra avvisa dove cade), "CLONK!": lui resta a batteria scarica e si addormenta in piedi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 200, 210)
	local GREEN = Color3.fromRGB(90, 230, 90)
	local RED = Color3.fromRGB(255, 70, 60)
	local MOANS = { "UFF...", "UFFA...", "NON CE LA FACCIO..." }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local lilac = item.colors[1] or Color3.fromRGB(200, 160, 255)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 90, 220))
			local body = S.part({ size = Vector3.new(2.4, 4, 1.4) * sz, color = lilac, mat = "Glass", transp = 0.35, life = 3.2 })
			local nub = S.part({ size = Vector3.new(1, 0.5, 0.8) * sz, color = SILVER, mat = "Metal", life = 3.2 })
			local bars = {}
			for j = 1, 4 do
				bars[j] = S.part({ size = Vector3.new(1.8, 0.6, 1.5) * sz, color = GREEN, neon = true, life = 3.2 })
			end
			-- st.cf = dove sta la batteria (centro), st.tilt = inclinazione
			local st = { tilt = 0, s = 0.1 }
			local function headCF(t)
				return CFrame.new(G.pos(u) + UP * (6.5 + math.sin(t * 3) * 0.2)) * CFrame.Angles(0, t * 0.8, 0)
			end
			st.cf = headCF(0)
			S.loop(function(dt, t)
				if st.done or not body.Parent then
					return false
				end
				if st.follow ~= false and u.alive then
					st.cf = headCF(t)
				end
				local F = st.cf * CFrame.Angles(0, 0, st.tilt)
				local s = st.s * sz
				body.Size = Vector3.new(2.4, 4, 1.4) * s
				body.CFrame = F
				nub.CFrame = F * CFrame.new(0, 2.25 * s, 0)
				for j = 1, 4 do
					if bars[j].Parent then
						bars[j].Size = Vector3.new(1.8, 0.6, 1.5) * s
						bars[j].CFrame = F * CFrame.new(0, (-1.35 + (j - 1) * 0.9) * s, 0)
					end
				end
				return t < 3.2
			end, 3.3)
			S.anim(0.25, function(a)
				st.s = 0.1 + 0.9 * S.ease.back(a)
			end)
			S.say(body, "ENERGIA AL 100%", GREEN, 0.5)
			for j = 4, 2, -1 do
				G.after(0.35 + (4 - j) * 0.3, function()
					if not (S.alive(rec) and bars[j].Parent) then
						return
					end
					S.show("sparkle", bars[j].Position, { c = GREEN, n = 4 })
					bars[j]:Destroy()
					for m = 1, j - 1 do
						if bars[m].Parent and j <= 3 then
							bars[m].Color = RED
						end
					end
					S.say(body, MOANS[5 - j], lilac, 0.4)
				end, "stanchezza tacca")
			end
			S.seq({
				{ 1.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					st.follow = false
					S.warn(st.P, 4.2 * sz, 0.75, c)
					S.say(body, "TE LA PASSO!", c, 0.7)
					local from = st.cf.Position
					local to = st.P + UP * 2.2 * sz
					S.anim(0.7, function(a)
						local p = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 6
						st.cf = CFrame.new(p) * CFrame.Angles(0, a * 6, a * 4)
					end)
				end },
				{ 2.0, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.cf = CFrame.new(P + UP * 2.2 * sz)
					S.show("label", P + UP * 6, { tx = "CLONK!", c = RED, size = 1.3 })
					S.show("smoke", P + UP, { c = lilac, n = 6 })
					S.shake(P, 0.5)
					local _, list = S.hit(u, P, 4.2 * sz, 9 * k, { knock = 10, fx = item.fx, bag = rec })
					for n = 1, #(list or {}) do
						S.status(list[n].u, "sleep", 1.6, 1, u)
					end
					if bars[1].Parent then
						S.say(P + UP * 7, "BATTERIA SCARICA!", RED, 1)
					end
					S.anim(0.4, function(a)
						local b = S.ease.bounce(a)
						st.tilt = b * math.pi / 2
						st.cf = CFrame.new(P + UP * (2.2 - 1.4 * b) * sz)
					end)
				end },
				{ 2.8, function()
					st.done = true
					S.fade(body, 0.3)
					S.fade(nub, 0.3)
					if bars[1].Parent then
						S.fade(bars[1], 0.3)
					end
				end },
			})
		end,
	}
end
