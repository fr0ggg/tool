-- GERMOGLI DI SOIA (stella T, trap): i germogli che si attorcigliano alle caviglie restano. In piu' attorno al
-- nemico spuntano uno dopo l'altro otto germoglietti bianchi con la testolina gialla, "SPUNTA! SPUNTA!", che
-- si girano tutti verso di lui e annuiscono curiosi: "PIACERE, SOIA!". Poi si allungano e si chinano su di lui,
-- intrecciandosi alle caviglie (il cerchio avvisa). Le testoline tremano... e "POP POP POP!": i semini
-- saltano via tutti insieme come tappi e lo bersagliano da ogni lato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEM = Color3.fromRGB(245, 245, 225)
	local BEAN = Color3.fromRGB(235, 215, 90)
	local N = 8
	local R = 4.5

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEM
		local cB = item.colors[2] or BEAN
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 220, 90))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local L = 3.3
		local sp = {}
		for i = 1, N do
			local an = (i - 1) * math.pi * 2 / N
			local dir = Vector3.new(math.cos(an), 0, math.sin(an))
			sp[i] = {
				base = P + dir * R,
				dir = dir,
				h = 0,
				stem = S.part({ size = Vector3.new(0.25, 0.25, 0.2), color = cS, life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cB, life = L }),
			}
		end
		-- lean = quanto si chinano verso il centro, nod = annuire, tr = tremito, free = teste in volo
		local st = { lean = 0, nod = 0, tr = 0, free = false }
		S.loop(function(dt, t)
			if not sp[1].stem.Parent then
				return false
			end
			for i = 1, N do
				local q = sp[i]
				local h = math.max(0.05, q.h)
				local top = q.base + UP * (h * (1 - 0.65 * st.lean)) - q.dir * (R - 0.6) * st.lean
				top = top - q.dir * (math.sin(t * 9 + i) * 0.25 * st.nod) + Vector3.new(math.sin(t * 60 + i) * st.tr, 0, 0)
				local len = (top - q.base).Magnitude
				q.stem.Size = Vector3.new(0.25, 0.25, math.max(0.1, len))
				q.stem.CFrame = CFrame.lookAt((q.base + top) / 2, top)
				if not st.free then
					q.head.CFrame = CFrame.new(top + UP * 0.3)
				end
			end
			return S.alive(rec)
		end, L)
		S.warn(P, R + 0.4, 1.05, c)
		S.say(P + UP * 6, "SPUNTA! SPUNTA!", cS, 0.6)
		for i = 1, N do
			G.after(0.04 + (i - 1) * 0.06, function()
				local q = sp[i]
				S.anim(0.2, function(a)
					q.h = 2.4 * S.ease.back(a)
				end)
			end, "germogli spunta")
		end
		S.seq({
			{ 0.6, function()
				st.nod = 1
				S.say(P + UP * 6, "PIACERE, SOIA!", cB, 0.5)
			end },
			{ 0.85, function()
				st.nod = 0
				for i = 1, N do
					local q = sp[i]
					S.anim(0.25, function(a)
						q.h = 2.4 + 2.2 * a
						st.lean = S.ease.out(a)
					end)
				end
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "INTRECCIO!", c = cS, size = 1 })
				local _, list = S.hit(u, P, R + 0.4, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1, 1, u)
				end
			end },
			{ 1.4, function()
				st.tr = 0.12
				S.warn(P, 3.2, 0.65, c)
				S.say(P + UP * 5, "...POP?", cB, 0.5)
			end },
			{ 2.05, function()
				st.tr = 0
				st.free = true
				for i = 1, N do
					local hd = sp[i].head
					S.fly(hd, hd.Position, P + UP * 2 + sp[i].dir * 0.6, 0.18, 1.5, function()
						S.fly(hd, hd.Position, S.ground(P + sp[i].dir * 6) + UP * 0.4, 0.4, 3)
						S.fade(hd, 0.5)
					end)
				end
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "POP POP POP!", c = cB, size = 1.3 })
				S.fx("pop", { c = cB, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3.2, 7 * k, { knock = 14, up = 10, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				for i = 1, N do
					local q = sp[i]
					S.anim(0.4, function(a)
						q.h = 4.6 * (1 - a)
						st.lean = 1 - a
					end)
				end
			end },
			{ 2.85, function()
				for i = 1, N do
					S.fade(sp[i].stem, 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "germogli_di_soia")
		end,
	}
end
